/* 32-bit helper of ServerInstall for the image archive.
     imagehost.exe IN OUT      unpacks images of packing type 4 with the redux_runtime.dll of the user's official game
     imagehost.exe z IN OUT    packs data the way the game client expects it (zlib, sync flush, no end block)
   IN: count, then (size, data) each. Build: see Build-ImageHost.cmd */
#include <windows.h>
#include <stdio.h>
#include <malloc.h>
#include "zlib.h"
typedef unsigned U;
typedef unsigned char B;
typedef U(__cdecl *F2)(U, void *);
typedef U(__cdecl *F3)(void *, size_t, size_t);
typedef U(__cdecl *FD)(void *, U, U *);
static FD getDesc;
static B *level[24];
static U surf[24][12], desc[16], levels, done;

static void *__stdcall onBegin(void *h, size_t u, U oi, U m, U *s)
{
    if (m == 0) { memset(desc, 0, 64); getDesc(h, oi, desc); }
    if (m >= 24) return 0;
    memcpy(surf[m], s, 48);
    levels = m + 1;
    if (!level[m]) level[m] = (B *)_aligned_malloc(m ? 16 << 20 : 64 << 20, 16);
    return level[m];
}
static void __stdcall onDone(void *h, size_t u, U oi) { done++; }

static int pack(FILE *i, FILE *o)
{
    U n, k, size;
    if (fread(&n, 4, 1, i) != 1) return 3;
    for (k = 0; k < n; k++)
    {
        B *d, *r; z_stream z; U cap;
        if (fread(&size, 4, 1, i) != 1) return 3;
        d = (B *)malloc(size + 1); cap = size + size / 100 + 1024; r = (B *)malloc(cap);
        if (!d || !r || fread(d, 1, size, i) != size) return 3;
        memset(&z, 0, sizeof z);
        if (deflateInit(&z, 6) != Z_OK) return 4;
        z.next_in = d; z.avail_in = size; z.next_out = r; z.avail_out = cap;
        if (deflate(&z, Z_SYNC_FLUSH) != Z_OK || z.avail_in || !z.avail_out) return 4;
        size = (U)z.total_out;
        fwrite(&size, 4, 1, o); fwrite(r, 1, size, o);
        deflateEnd(&z); free(d); free(r);
    }
    return 0;
}

int main(int c, char **v)
{
    FILE *i, *o; U n, k, size, m; F2 set; F3 run; HMODULE dll; int zip = c == 4 && v[1][0] == 'z', r = 0;
    if (c < 3) return 1;
    i = fopen(v[c - 2], "rb"); o = fopen(v[c - 1], "wb");
    if (!i || !o) return 1;
    if (zip) { r = pack(i, o); if (fclose(o)) r = 5; return r; }
    dll = LoadLibraryA("redux_runtime.dll");
    if (!dll) { printf("LoadLibrary %lu\n", GetLastError()); return 2; }
    set = (F2)GetProcAddress(dll, "reduxCallbackSet"); run = (F3)GetProcAddress(dll, "reduxHandleDecompress"); getDesc = (FD)GetProcAddress(dll, "reduxHandleGetOutputDesc");
    if (!set || !run || !getDesc) return 2;
    set(6, onBegin); set(7, onDone);
    if (fread(&n, 4, 1, i) != 1) return 3;
    for (k = 0; k < n; k++)
    {
        U q[3]; B *d;
        if (fread(&size, 4, 1, i) != 1) return 3;
        d = (B *)_aligned_malloc(size + 64, 16); memset(d + size, 0, 64);
        if (fread(d, 1, size, i) != size) return 3;
        levels = done = 0; memset(surf, 0, sizeof surf);
        q[0] = run(d, size, 1); q[1] = levels; q[2] = done;
        fwrite(q, 4, 3, o); fwrite(desc, 4, 16, o);
        for (m = 0; m < levels; m++) { U b = surf[m][3]; if (b > 16u << 20) b = 0; fwrite(surf[m], 4, 12, o); fwrite(&b, 4, 1, o); fwrite(level[m], 1, b, o); }
        _aligned_free(d);
    }
    return fclose(o) ? 5 : 0;
}
