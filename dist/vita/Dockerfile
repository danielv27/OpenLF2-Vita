FROM vitasdk/vitasdk@sha256:b409bd9752824c88b76aac628dd9a497e3bd7d35860c933f9bd327b645efec33

# LuaJIT's 32-bit Vita VM generator requires a 32-bit native host compiler.
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    --no-install-recommends gcc-multilib && rm -rf /var/lib/apt/lists/*

# The image's curl archive uses an older OpenSSL ABI than its crypto archive.
# VitaSDK's current mbedTLS variant replaces that mismatched package.
RUN printf 'y\ny\n' | vdpm install curl-mbedtls \
    && vdpm list curl-mbedtls | grep -Fx 'curl-mbedtls 8.22.0-1'

# LF2's music is WMA v2, which VitaSDK's FFmpeg package leaves out: without it every
# track fails to open. Rebuild FFmpeg with that package's own recipe (vitasdk/packages,
# ffmpeg/VITABUILD 9.0.2-1) plus the WMA v1/v2 decoders, installed over the stock copy.
RUN curl -fsSLo /tmp/ffmpeg.tar.xz https://ffmpeg.org/releases/ffmpeg-9.0.2.tar.xz \
    && echo '8c3850283eb25fa026482078a04051e0be17347b09ef81a0849bec15a96e002e  /tmp/ffmpeg.tar.xz' \
        | sha256sum -c - \
    && mkdir /tmp/ffmpeg && tar -xJf /tmp/ffmpeg.tar.xz -C /tmp/ffmpeg --strip-components=1 \
    && cd /tmp/ffmpeg && ./configure --prefix="$VITASDK/arm-vita-eabi" \
        --enable-cross-compile --cross-prefix="$VITASDK/bin/arm-vita-eabi-" \
        --disable-shared --disable-runtime-cpudetect --disable-armv5te --disable-programs \
        --disable-doc --disable-network --enable-libmp3lame --disable-everything \
        --enable-decoder=aac,adpcm_ima_qt,alac,ape,ac3,cinepak,flac,mp3,mpeg4,opus,pcm_s16le,pcm_s24le,pcm_s32le,pcm_s8,pcm_u8,svq1,tta,vorbis,wmalossless,wavpack,wmav1,wmav2 \
        --enable-demuxer=aac,ac3,aiff,ape,asf,avi,caf,cine,flac,matroska,mp3,mp4,m4a,pcm_s16le,pcm_s24le,pcm_s32le,pcm_s8,pcm_u8,ogg,opus,tta,wav,webm,wv \
        --enable-muxer=aac,ac3,aiff,ape,asf,avi,caf,flac,matroska,mp3,mp4,m4a,pcm_s16le,pcm_s24le,pcm_s32le,pcm_s8,pcm_u8,ogg,opus,tta,wav,webm,wv \
        --enable-encoder=aac,alac,ape,ac3,flac,libmp3lame,mpeg4,opus,pcm_s16le,pcm_s24le,pcm_s32le,pcm_s8,pcm_u8,tta,vorbis,wmalossless,wavpack \
        --enable-parser=aac,ac3,flac,h263,mpeg4video,mpegaudio,opus,vorbis \
        --enable-protocol=file --enable-static --enable-small --disable-debug \
        --arch=armv7-a --cpu=cortex-a9 --disable-armv6t2 --target-os=none \
        --extra-cflags=" -std=gnu11 -Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types -Wl,-q -O2 -ftree-vectorize -fomit-frame-pointer -ffast-math -D_BSD_SOURCE" \
        --extra-cxxflags=" -Wl,-q -O2 -ftree-vectorize -fomit-frame-pointer -ffast-math -fno-rtti -fno-exceptions -std=gnu++11 -Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types -D_BSD_SOURCE" \
        --extra-ldflags=" -L$VITASDK/lib " --extra-libs=-lmpg123 \
        --disable-bzlib --disable-iconv --disable-lzma --disable-sdl2 \
        --disable-securetransport --disable-xlib --enable-pthreads \
    && make -j"$(nproc)" && make install \
    && "$VITASDK/bin/arm-vita-eabi-nm" "$VITASDK/arm-vita-eabi/lib/libavcodec.a" \
        | grep -q ' [DR] ff_wmav2_decoder$' \
    && cd / && rm -rf /tmp/ffmpeg /tmp/ffmpeg.tar.xz
