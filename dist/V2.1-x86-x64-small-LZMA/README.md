# UPX V2.1 — Win32 x86 + Win64 x64 small LZMA

V2.1 carries the x86 DEC10 and x64 DEC20 micro-LZMA decoder paths. Both Windows release executables report the `V2.1` suffix, target PE x86/x64 only, use static libgcc/libstdc++, disable ASLR/base relocations for the UPX host executable, and are self-compressed with `--small --lzma`.

| Asset | Host architecture | Packed size |
|---|---:|---:|
| `upx-x86.exe` | x86 | 493,568 bytes |
| `upx-x64.exe` | x64 | 475,136 bytes |

The release packaging script is `tools/pack-v21-release.ps1`. It applies `--small --lzma` to both inputs, runs `-t` and version checks, and refreshes `SHA256SUMS.txt`.

Built with WinLibs MinGW-w64 GCC 16.2.0 and CMake 4.4.4. Each self-compressed artifact passed `upx -t`, launched and printed `V2.1`; unpacked copies also launched successfully.

PE smoke checks: the x86 fixture packed from 58,880 to 29,696 bytes; it has GUARD_CF enabled, so this fixture required `--force` and the packed output ran successfully (`tbox\maco`, exit 0). `--force` disables that mitigation in the packed file. The x64 fixture packed from 19,968 to 9,216 bytes without `--force`; `upx -t` passed and its test program exited 23 as expected.
