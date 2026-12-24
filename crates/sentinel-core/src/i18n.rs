//! UI language selection.
//!
//! The English text in the source code is the canonical key: `tr!("…")`
//! looks it up in the generated table (`i18n_tr.rs`, produced by
//! `tools/gen_i18n.py` from `locales/zh-CN.json`) when Chinese is active and
//! returns the English text unchanged otherwise. English is the default, so
//! tests and the original behaviour are unaffected unless the user (or the
//! `SENTINEL_LANG` environment variable) picks Chinese.

use std::sync::atomic::{AtomicBool, Ordering};

use serde::{Deserialize, Serialize};

/// Language setting. `System` follows the Windows display language.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Language {
    #[default]
    System,
    English,
    Chinese,
}

impl Language {
    pub const ALL: [Language; 3] = [Language::System, Language::English, Language::Chinese];
}

static CHINESE: AtomicBool = AtomicBool::new(false);

/// Whether translations are active right now.
pub fn is_zh() -> bool {
    CHINESE.load(Ordering::Relaxed)
}

/// Activate or deactivate the Chinese translations.
pub fn set_chinese(on: bool) {
    CHINESE.store(on, Ordering::Relaxed);
}

/// Resolve a language setting to "use Chinese?".
///
/// `SENTINEL_LANG` (`zh` / `en`) overrides the setting — handy for testing the
/// other language without touching the settings file.
pub fn resolve(lang: Language, system_is_chinese: bool) -> bool {
    if let Ok(v) = std::env::var("SENTINEL_LANG") {
        match v.trim().to_ascii_lowercase().as_str() {
            "zh" | "zh-cn" | "zh_cn" | "zh-hans" | "chinese" | "cn" => return true,
            "en" | "en-us" | "en_us" | "english" => return false,
            _ => {}
        }
    }
    match lang {
        Language::System => system_is_chinese,
        Language::English => false,
        Language::Chinese => true,
    }
}

/// Apply a language setting (after resolving `System` against the OS).
pub fn apply(lang: Language, system_is_chinese: bool) {
    set_chinese(resolve(lang, system_is_chinese));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resolves_setting_and_system() {
        // (No SENTINEL_LANG in the test environment.)
        assert!(!resolve(Language::English, true));
        assert!(resolve(Language::Chinese, false));
        assert!(resolve(Language::System, true));
        assert!(!resolve(Language::System, false));
    }
}
