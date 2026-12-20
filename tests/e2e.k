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
    print("E2E OK");
}
