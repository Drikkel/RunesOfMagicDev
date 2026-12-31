"""Unpack models, motions and textures from the game's .fdb archives for Creator Soul.

Creator Soul reads loose files only. This writes the archive contents into a separate folder;
the game folder is only read, never changed.

    python UnpackResources.py C:\\Runewaker\\Resource D:\\CreatorResources [filter ...]

Without a filter everything is unpacked (about 30 GB). A filter is the start of a path, for example
    model\\element  texture\\element  model\\character\\npc\\beer_girl
Loose files of the game folder win over the archives: copy "model", "texture", "motion" and "wdb" over
the result, then choose the folder in Creator Soul (File > Choose resource folder...).
"""
import collections
import glob
import mmap
import os
import struct
import sys
import zlib
from concurrent.futures import ProcessPoolExecutor

IMAGE = {5: b'DXT1', 6: b'DXT3', 7: b'DXT3', 8: b'DXT5'}


def index(path):
    with open(path, 'rb') as file:
        data = mmap.mmap(file.fileno(), 0, access=mmap.ACCESS_READ)
    count = struct.unpack('<I', data[4:8])[0]
    lengths = struct.unpack('<%di' % count, data[8 + 16 * count:8 + 20 * count])
    at, names = 12 + 20 * count, {}
    for i in range(count):
        offset = struct.unpack('<I', data[20 + 16 * i:24 + 16 * i])[0]
        if offset:
            names[data[at:at + lengths[i]].decode('latin1').lower()] = offset
        at += lengths[i] + 1
    return data, names


def dds(head, pixels):
    kind, width, height, mips = head[0], head[1], head[2], max(1, head[3] & 255)
    sizes = [(max(1, width >> i), max(1, height >> i)) for i in range(mips)]
    if kind == 4:
        expected = sum(w * h * 4 for w, h in sizes)
        form = struct.pack('<8I', 32, 0x41, 0, 32, 0xff0000, 0xff00, 0xff, 0xff000000)
    elif kind in IMAGE:
        block = 8 if kind == 5 else 16
        expected = sum(((w + 3) >> 2) * ((h + 3) >> 2) * block for w, h in sizes)
        form = struct.pack('<2I4s5I', 32, 4, IMAGE[kind], 0, 0, 0, 0, 0)
    else:
        raise ValueError('image format %d' % kind)
    if len(pixels) != expected:
        raise ValueError('image size')
    return (b'DDS ' + struct.pack('<7I', 124, 0xA1007, height, width, 0, 0, mips) + bytes(44) + form +
            struct.pack('<5I', 0x401008, 0, 0, 0, 0) + pixels)


def read(data, offset):
    _, kind, packed, size, packed_size = struct.unpack('<5I', data[offset:offset + 20])
    at = offset + 32 + struct.unpack('<I', data[offset + 28:offset + 32])[0]
    head = None
    if kind == 2:
        head = struct.unpack('<4I', data[at:at + 16])
        at += 16
    body = data[at:at + (packed_size if packed else size)]
    if packed == 3:
        body = zlib.decompressobj().decompress(body)
    elif packed:
        raise ValueError('compression %d' % packed)
    return dds(head, body) if head else body


def unpack(job):
    archive, target, filters, part, parts = job
    data, names = index(archive)
    count = collections.Counter()
    for i, name in enumerate(sorted(names)):
        if i % parts != part or '..' in name or ':' in name or name.startswith('\\'):
            continue
        if filters and not name.startswith(filters):
            continue
        path = os.path.join(target, *name.split('\\'))
        if os.path.exists(path):
            count['already there'] += 1
            continue
        try:
            body = read(data, names[name])
        except (ValueError, zlib.error, struct.error) as error:
            count['skipped: %s' % error] += 1
            continue
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'wb') as out:
            out.write(body)
        count['unpacked'] += 1
    return count


if __name__ == '__main__':
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    source, target = (os.path.abspath(p) for p in sys.argv[1:3])
    if os.path.normcase(source) == os.path.normcase(target):
        sys.exit('The target must be another folder than the game folder.')
    filters = tuple(f.lower().replace('/', '\\') for f in sys.argv[3:])
    archives = [a for n in ('model', 'motion', 'texture*') for a in glob.glob(os.path.join(source, 'fdb', n + '.fdb'))]
    if not archives:
        sys.exit('No .fdb archives in ' + os.path.join(source, 'fdb'))
    jobs = [(a, target, filters, part, 3) for a in archives for part in range(3)]
    total = collections.Counter()
    with ProcessPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        for count in pool.map(unpack, jobs):
            total += count
    for name, number in total.most_common():
        print('%8d  %s' % (number, name))
