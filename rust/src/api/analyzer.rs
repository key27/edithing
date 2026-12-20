use flutter_rust_bridge::frb;

#[derive(Debug, Clone)]
pub struct Diagnostic {
    pub line: usize,
    pub column: usize,
    pub message: String,
    pub suggestion: Option<String>,
    pub diagnostic_type: String, // "Typo", "Syntax", "Command"
}

#[frb(sync)]
pub fn analyze_code(content: String, file_ext: String) -> Vec<Diagnostic> {
    let mut diagnostics = Vec::new();
    let lines: Vec<&str> = content.lines().collect();

    // Common typo dictionary (misspelled -> correction)
    let common_typos = [
        ("teh", "the"),
        ("recieve", "receive"),
        ("seperate", "separate"),
        ("occured", "occurred"),
        ("untill", "until"),
        ("environment", "environment"),
        ("definately", "definitely"),
        ("neccesary", "necessary"),
        ("beleive", "believe"),
    ];

    for (line_idx, line) in lines.iter().enumerate() {
        let line_num = line_idx + 1;

        // 1. Typo checks (word-level matching)
        let words: Vec<&str> = line.split(|c: char| !c.is_alphabetic() && c != '_').collect();
        for word in words {
            let lower = word.to_lowercase();
            for &(typo, correct) in &common_typos {
                if lower == typo {
                    if let Some(pos) = line.find(word) {
                        diagnostics.push(Diagnostic {
                            line: line_num,
                            column: pos + 1,
                            message: format!("Possible typo found: '{}'", word),
                            suggestion: Some(correct.to_string()),
                            diagnostic_type: "Typo".to_string(),
                        });
                    }
                }
            }
        }

        // 2. Syntax checks based on file extension
        let ext = file_ext.to_lowercase();
        if ext == "rs" || ext == "js" || ext == "ts" {
            // Check for missing semicolon on statements ending with assignment/expression
            let trimmed = line.trim();
            if !trimmed.is_empty()
                && !trimmed.ends_with(';')
                && !trimmed.ends_with('{')
                && !trimmed.ends_with('}')
                && !trimmed.ends_with(':')
                && !trimmed.ends_with(',')
                && !trimmed.starts_with("//")
                && !trimmed.starts_with("fn ")
                && !trimmed.starts_with("if ")
                && !trimmed.starts_with("else")
                && !trimmed.starts_with("for ")
                && !trimmed.starts_with("while ")
                && !trimmed.starts_with("class ")
                && !trimmed.starts_with("struct ")
                && !trimmed.starts_with("pub ")
                && !trimmed.starts_with("import ")
                && !trimmed.starts_with("let mut ")
                && !trimmed.starts_with("let ")
            {
                // Heuristic check for assignment or expression
                if trimmed.contains('=') || trimmed.contains("return") || trimmed.contains("print") {
                    diagnostics.push(Diagnostic {
                        line: line_num,
                        column: line.len(),
                        message: "Possible missing semicolon".to_string(),
                        suggestion: Some(format!("{};", trimmed)),
                        diagnostic_type: "Syntax".to_string(),
                    });
                }
            }
        }

        // 3. Command / CLI syntax check (e.g. for batch/shell or command inputs)
        if ext == "sh" || ext == "bat" || ext == "ps1" {
            if line.contains("rm -rf /") {
                diagnostics.push(Diagnostic {
                    line: line_num,
                    column: 1,
                    message: "Dangerous command detected: 'rm -rf /'".to_string(),
                    suggestion: Some("Verify path before deleting".to_string()),
                    diagnostic_type: "Command".to_string(),
                });
            }
        }
    }

    // 4. Global bracket matching check
    let mut paren_stack = Vec::new();
    let mut brace_stack = Vec::new();
    let mut bracket_stack = Vec::new();

    for (line_idx, line) in lines.iter().enumerate() {
        let line_num = line_idx + 1;
        for (char_idx, ch) in line.chars().enumerate() {
            match ch {
                '(' => paren_stack.push((line_num, char_idx + 1)),
                ')' => {
                    if paren_stack.pop().is_none() {
                        diagnostics.push(Diagnostic {
                            line: line_num,
                            column: char_idx + 1,
                            message: "Unmatched closing parenthesis ')'".to_string(),
                            suggestion: Some("Remove extra ')'".to_string()),
                            diagnostic_type: "Syntax".to_string(),
                        });
                    }
                }
                '{' => brace_stack.push((line_num, char_idx + 1)),
                '}' => {
                    if brace_stack.pop().is_none() {
                        diagnostics.push(Diagnostic {
                            line: line_num,
                            column: char_idx + 1,
                            message: "Unmatched closing brace '}'".to_string(),
                            suggestion: Some("Remove extra '}'".to_string()),
                            diagnostic_type: "Syntax".to_string(),
                        });
                    }
                }
                '[' => bracket_stack.push((line_num, char_idx + 1)),
                ']' => {
                    if bracket_stack.pop().is_none() {
                        diagnostics.push(Diagnostic {
                            line: line_num,
                            column: char_idx + 1,
                            message: "Unmatched closing bracket ']'".to_string(),
                            suggestion: Some("Remove extra ']'".to_string()),
                            diagnostic_type: "Syntax".to_string(),
                        });
                    }
                }
                _ => {}
            }
        }
    }

    for (line_num, col) in paren_stack {
        diagnostics.push(Diagnostic {
            line: line_num,
            column: col,
            message: "Unclosed parenthesis '('".to_string(),
            suggestion: Some("Add ')'".to_string()),
            diagnostic_type: "Syntax".to_string(),
        });
    }
    for (line_num, col) in brace_stack {
        diagnostics.push(Diagnostic {
            line: line_num,
            column: col,
            message: "Unclosed brace '{'".to_string(),
            suggestion: Some("Add '}'".to_string()),
            diagnostic_type: "Syntax".to_string(),
        });
    }
    for (line_num, col) in bracket_stack {
        diagnostics.push(Diagnostic {
            line: line_num,
            column: col,
            message: "Unclosed bracket '['".to_string(),
            suggestion: Some("Add ']'".to_string()),
            diagnostic_type: "Syntax".to_string(),
        });
    }

    diagnostics
}
