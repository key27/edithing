use std::fs;

pub struct FileResult {
    pub content: String,
    pub encoding: String,
    pub success: bool,
    pub error_message: Option<String>,
}

#[flutter_rust_bridge::frb(sync)]
pub fn read_file_content(path: String) -> FileResult {
    match fs::read(&path) {
        Ok(mut bytes) => {
            // Check Byte Order Mark (BOM)
            if bytes.starts_with(&[0xEF, 0xBB, 0xBF]) {
                bytes.drain(0..3);
                match String::from_utf8(bytes) {
                    Ok(text) => FileResult {
                        content: text,
                        encoding: "UTF-8 with BOM".to_string(),
                        success: true,
                        error_message: None,
                    },
                    Err(e) => decode_lossy(&e.into_bytes(), "UTF-8 with BOM"),
                }
            } else if bytes.starts_with(&[0xFF, 0xFE]) {
                // UTF-16 LE
                let u16_bytes = &bytes[2..];
                let u16_vec: Vec<u16> = u16_bytes
                    .chunks_exact(2)
                    .map(|c| u16::from_le_bytes([c[0], c[1]]))
                    .collect();
                let text = String::from_utf16_lossy(&u16_vec);
                FileResult {
                    content: text,
                    encoding: "UTF-16 LE".to_string(),
                    success: true,
                    error_message: None,
                }
            } else if bytes.starts_with(&[0xFE, 0xFF]) {
                // UTF-16 BE
                let u16_bytes = &bytes[2..];
                let u16_vec: Vec<u16> = u16_bytes
                    .chunks_exact(2)
                    .map(|c| u16::from_be_bytes([c[0], c[1]]))
                    .collect();
                let text = String::from_utf16_lossy(&u16_vec);
                FileResult {
                    content: text,
                    encoding: "UTF-16 BE".to_string(),
                    success: true,
                    error_message: None,
                }
            } else {
                // Try UTF-8 first without cloning!
                match String::from_utf8(bytes) {
                    Ok(text) => FileResult {
                        content: text,
                        encoding: "UTF-8".to_string(),
                        success: true,
                        error_message: None,
                    },
                    Err(e) => {
                        let err_bytes = e.into_bytes();
                        let text: String = err_bytes.iter().map(|&b| b as char).collect();
                        FileResult {
                            content: text,
                            encoding: "ANSI (Windows-1252)".to_string(),
                            success: true,
                            error_message: None,
                        }
                    }
                }
            }
        }
        Err(e) => FileResult {
            content: String::new(),
            encoding: "Unknown".to_string(),
            success: false,
            error_message: Some(e.to_string()),
        },
    }
}

fn decode_lossy(bytes: &[u8], detected: &str) -> FileResult {
    let text = String::from_utf8_lossy(bytes).to_string();
    FileResult {
        content: text,
        encoding: format!("{detected} (Lossy)"),
        success: true,
        error_message: None,
    }
}

#[flutter_rust_bridge::frb(sync)]
pub fn save_file_content(path: String, content: String, encoding: String) -> FileResult {
    let bytes: Vec<u8> = match encoding.as_str() {
        "UTF-8 with BOM" => {
            let mut b = vec![0xEF, 0xBB, 0xBF];
            b.extend_from_slice(content.as_bytes());
            b
        }
        "UTF-16 LE" => {
            let mut b = vec![0xFF, 0xFE];
            for u in content.encode_utf16() {
                b.extend_from_slice(&u.to_le_bytes());
            }
            b
        }
        "UTF-16 BE" => {
            let mut b = vec![0xFE, 0xFF];
            for u in content.encode_utf16() {
                b.extend_from_slice(&u.to_be_bytes());
            }
            b
        }
        "ANSI (Windows-1252)" => {
            content.chars().map(|c| c as u32 as u8).collect()
        }
        _ => content.into_bytes(),
    };

    match fs::write(&path, bytes) {
        Ok(_) => FileResult {
            content: String::new(),
            encoding,
            success: true,
            error_message: None,
        },
        Err(e) => FileResult {
            content: String::new(),
            encoding,
            success: false,
            error_message: Some(e.to_string()),
        },
    }
}
