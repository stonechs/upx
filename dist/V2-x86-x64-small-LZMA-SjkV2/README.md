# UPX V2 SjkV2 release candidates

Both Windows host executables display the `SjkV2` suffix and are self-compressed with UPX using `--best --lzma`.

| File | Host architecture | Packed size |
|---|---:|---:|
| `upx-x64.exe` | x64 | 475,136 bytes |
| `upx-x86.exe` | x86 | 495,616 bytes |

Builds use WinLibs MinGW-w64 GCC 16.2.0 with static libgcc/libstdc++, `-Oz`, and PE ASLR/base relocations disabled for the UPX host executable. UPX target-format support remains limited to PE x86/x64. Both packed executables passed `upx -t`, launched successfully, printed the `SjkV2` version suffix, and were unpacked and launched successfully. SHA-256 values are in `SHA256SUMS.txt`.
