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

inline fn encode_len(vlen: i64, out: u8[>..]&) -> bool {
    if vlen < 0 || vlen > 2147483647 { return false; }
    if vlen < 128 {
        out.push(vlen as! u8);
        return true;
    }
    if vlen <= 255 {
        out.push(0x81);
        out.push(vlen as! u8);
        return true;
    }
    if vlen <= 65535 {
        out.push(0x82);
        out.push((vlen >> 8) as! u8);
        out.push(vlen as! u8);
        return true;
    }
    if vlen <= 16777215 {
        out.push(0x83);
        out.push((vlen >> 16) as! u8);
        out.push((vlen >> 8) as! u8);
        out.push(vlen as! u8);
        return true;
    }
    out.push(0x84);
    out.push((vlen >> 24) as! u8);
    out.push((vlen >> 16) as! u8);
    out.push((vlen >> 8) as! u8);
    out.push(vlen as! u8);
    return true;
}

inline fn encode_tlv(tag_class: i64, constructed: bool, tag_number: i64, value: const u8[:], out: u8[>..]&) -> bool {
    if tag_class < 0 || tag_class > 3 || tag_number < 0 || tag_number > 268435455 { return false; }
    let head = (tag_class << 6) | (if constructed { 0x20 } else { 0 });
    if tag_number < 31 {
        out.push((head | tag_number) as! u8);
    } else {
        out.push((head | 31) as! u8);
        var tmp: u8[5] = [0; 5];
        var len = 0;
        var t = tag_number;
        while t > 0 {
            tmp[len] = (t & 0x7f) as! u8;
            t >>= 7;
            len += 1;
        }
        while len > 0 {
            len -= 1;
            let b = tmp[len] | (if len > 0 { 0x80 } else { 0 });
            out.push(b as! u8);
        }
    }
    if !encode_len(value.len, out) { return false; }
    out.append(value);
    return true;
}

inline fn encode_bool(v: bool, out: u8[>..]&) -> bool {
    out.push(0x01);
    out.push(0x01);
    out.push((if v { 0xff } else { 0x00 }) as! u8);
    return true;
}

inline fn encode_octet_string(data: const u8[:], out: u8[>..]&) -> bool {
    out.push(0x04);
    if !encode_len(data.len, out) { return false; }
    out.append(data);
    return true;
}

inline fn encode_int(v: i64, out: u8[>..]&) -> bool {
    var bytes: u8[8] = [0; 8];
    var n = 8;
    for i in 8 {
        bytes[7 - i] = (v >> (8 * i)) as! u8;
    }
    var start = 0;
    while start < 7 {
        let cur = bytes[start];
        let nxt = bytes[start + 1];
        if (cur == 0 && (nxt & 0x80) == 0) || (cur == 0xff && (nxt & 0x80) != 0) {
            start += 1;
        } else {
            break;
        }
    }
    let vlen = n - start;
    out.push(0x02);
    out.push(vlen as! u8);
    for i in start..n {
        out.push(bytes[i]);
    }
    return true;
}

inline fn decode_int(buf: const u8[:], out: i64&, total_len: i64&) -> i64 {
    var tlv = Asn1Tlv { .. };
    let rc = decode_tag(buf, tlv);
    if rc != 0 { return rc; }
    if tlv.tag_class != 0 || tlv.constructed || tlv.tag_number != 2 || tlv.value_len < 1 || tlv.value_len > 8 {
        return 2;
    }
    let p = tlv.value_offset;
    let first = buf[p] as i64;
    var acc: i64 = if (first & 0x80) != 0 { -1 } else { 0 };
    for i in tlv.value_len {
        acc = (acc << 8) | buf[p + i];
    }
    out = acc;
    total_len = tlv.total_len;
    return 0;
}
