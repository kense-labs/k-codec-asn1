namespace codec_asn1;

import std;
import .internal.codec_asn1_core;

struct Asn1Tlv {
    tag_class:    i64  = 0,
    constructed:  bool = false,
    tag_number:   i64  = 0,
    value_offset: i64  = 0,
    value_len:    i64  = 0,
    total_len:    i64  = 0,
}

inline fn asn1_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_header"; }
    if rc == 2 { return "invalid_length"; }
    return "truncated_value";
}

inline fn decode_tag(buf: const u8[:], out: Asn1Tlv&) -> i64 {
    out = Asn1Tlv { .. };
    if buf.len < 2 {
        return 1;
    }
    let first = buf[0] as i64;
    let cls = (first >> 6) & 3;
    let cons = ((first >> 5) & 1) != 0;
    var tag_num = first & 31;
    var pos: i64 = 1;
    if tag_num == 31 {
        tag_num = 0;
        var steps: i64 = 0;
        while pos < buf.len {
            let b = buf[pos] as i64;
            tag_num = (tag_num << 7) | (b & 0x7f);
            pos += 1;
            steps += 1;
            if (b & 0x80) == 0 {
                break;
            }
            if steps >= 4 || pos >= buf.len {
                return 1;
            }
        }
    }
    let vlen, val_off, ok = codec_asn1_core::decode_len_bytes(buf, pos);
    if !ok {
        return 2;
    }
    if val_off + vlen > buf.len {
        return 3;
    }
    out = Asn1Tlv {
        tag_class:    cls,
        constructed:  cons,
        tag_number:   tag_num,
        value_offset: val_off,
        value_len:    vlen,
        total_len:    val_off + vlen,
    };
    return 0;
}
