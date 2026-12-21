import std;
import codec_asn1 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    var buf: u8[>..] = [];
    for cls in 4 {
        for declared in 0..4 {
            for actual_len in 0..4 {
                buf.clear();
                buf.push(((cls << 6) | 4) as! u8);
                buf.push(declared as! u8);
                for j in actual_len {
                    buf.push(0xaa);
                }
                let expected = declared <= actual_len;
                var tlv = codec_asn1::Asn1Tlv { .. };
                let rc = codec_asn1::decode_tag(buf[..], tlv);
                let actual = rc == 0;
                let post = if expected {
                    tlv.tag_class == cls && tlv.value_len == declared && tlv.total_len == 2 + declared
                } else {
                    tlv.total_len == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    for j in 32 {
        buf.clear();
        let x = j * 23 - 300;
        let ok1 = codec_asn1::encode_int(x, buf);
        var got: i64 = 0; var tlen: i64 = 0;
        let rc = codec_asn1::decode_int(buf[..], got, tlen);
        law(idx, true, ok1 && rc == 0, got == x && tlen == buf.len);
        idx += 1;
    }
}
