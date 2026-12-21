namespace codec_asn1_core;

import std;

inline fn decode_len_bytes(buf: const u8[:], pos: i64) -> i64, i64, bool {
    if pos < 0 || pos >= buf.len {
        return 0, 0, false;
    }
    let b0 = buf[pos] as i64;
    if (b0 & 0x80) == 0 {
        return b0, pos + 1, true;
    }
    let nbytes = b0 & 0x7f;
    if nbytes == 0 || nbytes > 4 || pos + 1 + nbytes > buf.len {
        return 0, 0, false;
    }
    let p = pos + 1;
    var acc: i64 = 0;
    if nbytes == 1 {
        acc = buf[p];
    } else if nbytes == 2 {
        acc = ((buf[p] as i64) << 8) | buf[p + 1];
    } else if nbytes == 3 {
        acc = ((buf[p] as i64) << 16) | ((buf[p + 1] as i64) << 8) | buf[p + 2];
    } else {
        acc = ((buf[p] as i64) << 24) | ((buf[p + 1] as i64) << 16) | ((buf[p + 2] as i64) << 8) | buf[p + 3];
    }
    return acc, p + nbytes, true;
}
