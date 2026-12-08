"""Publish the already signed Windows/Ubuntu toolchain to one OCI image repository."""
import gzip
import hashlib
import json
import argparse
from pathlib import Path
import re
import shutil
import subprocess
import tarfile
import tempfile

REGISTRY = 'docker.io/ericyexuanzhe/chipmind-toolchain'
MIRROR = 'EricYXZ/ChipMind-Toolchain'
KEY = '-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAyxz8hth6Y/u8dIXOeqvnCrAivsODlXyMhoUTXz81+GE=\n-----END PUBLIC KEY-----\n'
LOCK = {'orfs': 'sha256:ee88641037a1c8e3403203bdca2b6256bf44a7957fa26719c8463ba638d76f9d',
        'simulation': 'sha256:3d37842e9b5137ebcdc54f0d8a91d438fd40014b13977bb57912c9a372421777'}


def run(*args, **kwargs):
    subprocess.run(args, check=True, **kwargs)


def asset(tag, name, root, local):
    if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]{0,159}', name):
        raise ValueError('Invalid asset name')
    dest = root / name
    if local:
        shutil.copyfile(local / name, dest)
        return dest
    run('curl', '-fsSL', '--retry', '4', '-o', dest,
        f'https://github.com/{MIRROR}/releases/download/{tag}/{name}')
    return dest


def manifest(tag, target, root, local):
    import base64
    raw = json.loads(asset(tag, f'toolchain-{target}.json', root, local).read_bytes())
    fields = ('name', 'size', 'sha256')
    def item(row):
        return {k: row[k] for k in fields}
    payload = {k: raw[k] for k in ('schemaVersion', 'appVersion', 'target')}
    if payload != dict(schemaVersion=1, appVersion=tag[1:], target=target):
        raise ValueError('Manifest identity mismatch')
    payload['components'] = [dict(item(c), parts=[item(p) for p in c['parts']]) for c in raw['components']]
    (root/'payload').write_bytes(json.dumps(payload, separators=(',', ':')).encode())
    (root/'key').write_text(KEY)
    (root/'sig').write_bytes(base64.b64decode(raw['signature'], validate=True))
    run('openssl', 'pkeyutl', '-verify', '-pubin', '-inkey', root/'key', '-rawin', '-in', root/'payload', '-sigfile', root/'sig')
    return payload['components']


def materialize(tag, c, root, local):
    out = root/'verified-input'
    with out.open('wb') as sink:
        for part in c['parts']:
            file = asset(tag, part['name'], root, local)
            with file.open('rb') as src:
                if file.stat().st_size != part['size'] or hashlib.file_digest(src, 'sha256').hexdigest() != part['sha256']:
                    raise ValueError('Volume digest mismatch')
                src.seek(0)
                shutil.copyfileobj(src, sink, 1024*1024)
            file.unlink()
    with out.open('rb') as src:
        if out.stat().st_size != c['size'] or hashlib.file_digest(src, 'sha256').hexdigest() != c['sha256']:
            raise ValueError('Component digest mismatch')
    return out


def push_runtime(file, root, tag):
    directory = root/'layout'
    directory.mkdir()
    with tarfile.open(file, 'r|*') as archive:
        for member in archive:
            name = member.name.removeprefix('./')
            if member.isfile() and re.fullmatch(r'oci-layout|index\.json|blobs/sha256/[a-f0-9]{64}', name):
                dest = directory/name
                dest.parent.mkdir(exist_ok=True, parents=True)
                with dest.open('xb') as output:
                    shutil.copyfileobj(archive.extractfile(member), output, 1024*1024)
    index = json.loads((directory/'index.json').read_bytes())
    by_digest = {r['digest']: r for r in index['manifests']}
    for name, digest in LOCK.items():
        by_digest[digest].setdefault('annotations', {})['org.opencontainers.image.ref.name'] = name
    (directory/'index.json').write_text(json.dumps(index))
    for name, digest in LOCK.items():
        push(directory, name, name+'-'+tag, digest)
    shutil.rmtree(directory)


def push(directory, source, tag, digest):
    ref = REGISTRY + ':' + tag
    run('skopeo', 'copy', '--retry-times', '3', '--all', '--preserve-digests',
        f'oci:{directory}:{source}', 'docker://'+ref)
    raw = subprocess.check_output(['skopeo', 'inspect', '--raw', 'docker://'+ref])
    if 'sha256:'+hashlib.sha256(raw).hexdigest() != digest:
        raise ValueError('Registry manifest digest mismatch: '+ref)


def push_bootstrap(file, root, c):
    directory = root/'bootstrap'
    blobs = directory/'blobs/sha256'
    blobs.mkdir(parents=True)
    def descriptor(file, media):
        with file.open('rb') as src:
            digest = hashlib.file_digest(src, 'sha256').hexdigest()
        result = dict(mediaType=media, size=file.stat().st_size, digest='sha256:'+digest)
        file.rename(blobs/digest)
        return result
    def json_blob(value, media):
        p = directory/'metadata'
        p.write_bytes(json.dumps(value, separators=(',', ':')).encode())
        return descriptor(p, 'application/vnd.oci.image.'+media)
    layer = directory/'layer'
    # One regular file at /payload. New devices can read this layer before Docker exists.
    with tarfile.open(layer, 'w', format=tarfile.USTAR_FORMAT) as tar, file.open('rb') as src:
        header = tarfile.TarInfo('payload')
        header.size = c['size']
        tar.addfile(header, src)
    with layer.open('rb') as src:
        diff = hashlib.file_digest(src, 'sha256').hexdigest()
        src.seek(0)
        with gzip.GzipFile(str(directory/'blob'), 'wb', compresslevel=1, mtime=0) as gz:
            shutil.copyfileobj(src, gz, 1024*1024)
    layer.unlink()
    compressed = descriptor(directory/'blob', 'application/vnd.oci.image.layer.v1.tar+gzip')
    config = json_blob(dict(architecture='amd64', os='linux', config={'Labels':{
        'org.opencontainers.image.source':'https://github.com/'+MIRROR}},
        rootfs=dict(type='layers', diff_ids=['sha256:'+diff])), 'config.v1+json')
    manifest = json_blob(dict(schemaVersion=2, mediaType='application/vnd.oci.image.manifest.v1+json',
                              config=config, layers=[compressed]), 'manifest.v1+json')
    manifest['annotations'] = {'org.opencontainers.image.ref.name':'bootstrap'}
    (directory/'index.json').write_text(json.dumps(dict(schemaVersion=2, manifests=[manifest])))
    (directory/'oci-layout').write_text('{"imageLayoutVersion":"1.0.0"}')
    push(directory, 'bootstrap', 'sha256-'+c['sha256'], manifest['digest'])
    shutil.rmtree(directory)


def main(tag, local):
    if not re.fullmatch(r'v\d+\.\d+\.\d+', tag):
        raise ValueError('Expected a stable version tag')
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        seen = set()
        for target in ('linux-x64', 'windows-x64'):
            for c in manifest(tag, target, root, local):
                if c['sha256'] in seen:
                    continue
                file = materialize(tag, c, root, local)
                if c['name'] == 'orfs-images.tar':
                    push_runtime(file, root, tag)
                else:
                    push_bootstrap(file, root, c)
                file.unlink()
                seen.add(c['sha256'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('tag')
    parser.add_argument('--assets', type=Path, help='Local signed staging directory; no Release upload required')
    args = parser.parse_args()
    main(args.tag, args.assets)
