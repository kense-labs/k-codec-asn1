namespace codec_asn1_core;

import std;

fn decode_len_bytes(buf: const u8[:], pos: i64) -> i64, i64, bool {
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
        acc = (acc << 8) | (buf[pos + 1 + i] as i64);
    }
    return acc, pos + 1 + nbytes, true;
}
