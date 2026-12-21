import std;
import codec_asn1 from "..";

fn main() {
    var tlv = codec_asn1::Asn1Tlv { .. };
    // SEQUENCE (0x30) len 3 payload [2,1,5]
    let seq: u8[5] = [0x30, 3, 2, 1, 5];
    assert(codec_asn1::decode_tag(seq, tlv) == 0);
    assert(tlv.tag_class == 0 && tlv.constructed && tlv.tag_number == 16 && tlv.value_len == 3 && tlv.total_len == 5);

    // Truncated payload rejected
    let trunc: u8[4] = [0x04, 5, 1, 2];
    let rc_t = codec_asn1::decode_tag(trunc, tlv);
    assert(rc_t == 3 && codec_asn1::asn1_diagnostic(rc_t) == "truncated_value" && tlv.total_len == 0);

    // High tag number 31 -> 0x1f 0x20 (tag 32), len 1, val 9
    let hi: u8[4] = [0x9f, 0x20, 1, 9];
    assert(codec_asn1::decode_tag(hi, tlv) == 0 && tlv.tag_class == 2 && tlv.tag_number == 32 && tlv.value_len == 1);

    // Short buf, long high-tag overflow, missing/invalid length, multi-byte definite length
    let too_short: u8[1] = [0x04];
    assert(codec_asn1::decode_tag(too_short, tlv) == 1);
    let hi_ovf: u8[6] = [0x9f, 0x81, 0x81, 0x81, 0x81, 0x01];
    assert(codec_asn1::decode_tag(hi_ovf, tlv) == 1);
    let no_len: u8[2] = [0x9f, 0x20];
    assert(codec_asn1::decode_tag(no_len, tlv) == 2);
    let bad_len: u8[2] = [0x04, 0x80];
    assert(codec_asn1::decode_tag(bad_len, tlv) == 2);
    let long_len: u8[5] = [0x04, 0x81, 0x02, 0xaa, 0xbb];
    assert(codec_asn1::decode_tag(long_len, tlv) == 0 && tlv.value_len == 2 && tlv.value_offset == 3);

    // Encoders and integer round-trip
    for v in [-100000, -129, -128, -1, 0, 1, 127, 128, 255, 65535, 100000] {
        var b: u8[>..] = [];
        assert(codec_asn1::encode_int(v, b));
        var got: i64 = 0; var tlen: i64 = 0;
        assert(codec_asn1::decode_int(b, got, tlen) == 0 && got == v && tlen == b.len);
    }
    var buf: u8[>..] = [];
    assert(codec_asn1::encode_bool(true, buf));
    assert(codec_asn1::decode_tag(buf, tlv) == 0 && tlv.tag_number == 1 && tlv.value_len == 1 && buf[tlv.value_offset] == 0xff);
    buf.clear();
    assert(codec_asn1::encode_octet_string("abc", buf));
    assert(codec_asn1::decode_tag(buf, tlv) == 0 && tlv.tag_number == 4 && buf[tlv.value_offset..tlv.total_len] == "abc");
    buf.clear();
    assert(codec_asn1::encode_tlv(2, false, 32, "x", buf));
    assert(codec_asn1::decode_tag(buf, tlv) == 0 && tlv.tag_class == 2 && tlv.tag_number == 32 && tlv.value_len == 1);
    print("E2E OK");
}
