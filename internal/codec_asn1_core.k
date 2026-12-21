namespace codec_asn1_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn decode_len_bytes(buf: const u8[:], pos: i64) -> i64, i64, bool {
    if pos >= buf.len {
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
    var acc: i64 = 0;
    for i in nbytes {
        acc = (acc << 8) | (_k_at(buf[..], pos + 1 + i));
    }
    return acc, pos + 1 + nbytes, true;
}
