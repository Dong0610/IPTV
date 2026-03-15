import Foundation


enum LanguageScreenType{
    case loading
    case language1
    case language2
}


final class LanguageHelper {
    static  var langCodeDefault: String  = "en"
    
    static func initLangDefault(){
        langCodeDefault = Locale.current.language.languageCode?.identifier ?? "en"
    }
}

struct LanguageItem: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let asset: String
    var isSelected: Bool = false
    var isDefautl: Bool = false
}
let languageList: [LanguageItem] = [
    .init(id: "ar",          name: "العربية",                 asset: "ic_flag_arab"),
    .init(id: "pt-BR",       name: "Português (Brasil)",      asset: "ic_flag_brazil"),
    .init(id: "bg",          name: "Български",               asset: "ic_flag_bulgary"),
    .init(id: "zh-Hans",     name: "中文（简体）",             asset: "ic_flag_china"),
    .init(id: "cs",          name: "Čeština",                 asset: "ic_flag_czech"),
    .init(id: "da",          name: "Dansk",                   asset: "ic_flag_denmark"),
    .init(id: "fil",         name: "Filipino",                asset: "ic_flag_filipino"),
    .init(id: "fi",          name: "Suomi",                   asset: "ic_flag_finland"),
    .init(id: "fr",          name: "Français",                asset: "ic_flag_france"),
    .init(id: "de",          name: "Deutsch",                 asset: "ic_flag_germany"),
    .init(id: "el",          name: "Ελληνικά",                asset: "ic_flag_greek"),
    .init(id: "hu",          name: "Magyar",                  asset: "ic_flag_hungary"),
    .init(id: "hi",          name: "हिन्दी",                   asset: "ic_flag_india"),
    .init(id: "id",          name: "Bahasa Indonesia",        asset: "ic_flag_indonesia"),
    .init(id: "fa",          name: "فارسی",                   asset: "ic_flag_iran"),
    .init(id: "he",          name: "עברית",                   asset: "ic_flag_israel"),
    .init(id: "it",          name: "Italiano",                asset: "ic_flag_italy"),
    .init(id: "ja",          name: "日本語",                   asset: "ic_flag_japan"),
    .init(id: "ms",          name: "Bahasa Melayu",           asset: "ic_flag_malaysia"),
    .init(id: "es-MX",       name: "Español (México)",        asset: "ic_flag_mexico"),
    .init(id: "nl",          name: "Nederlands",              asset: "ic_flag_netherlands"),
    .init(id: "ur",          name: "اردو",                    asset: "ic_flag_pakistan"),
    .init(id: "pl",          name: "Polski",                  asset: "ic_flag_poland"),
    .init(id: "pt-PT",       name: "Português (Portugal)",    asset: "ic_flag_portugal"),
    .init(id: "ro",          name: "Română",                  asset: "ic_flag_romania"),
    .init(id: "ru",          name: "Русский",                 asset: "ic_flag_russia"),
    .init(id: "sr",          name: "Srpski",                  asset: "ic_flag_serbia"),
    .init(id: "ko",          name: "한국어",                   asset: "ic_flag_south_korea"),
    .init(id: "es",          name: "Español",                 asset: "ic_flag_spain"),
    .init(id: "sv",          name: "Svenska",                 asset: "ic_flag_sweden"),
    .init(id: "zh-Hant-TW",  name: "中文（繁體）",             asset: "ic_flag_taiwan"),
    .init(id: "th",          name: "ไทย",                      asset: "ic_flag_thailand"),
    .init(id: "tr",          name: "Türkçe",                  asset: "ic_flag_turkey"),
    .init(id: "ar-AE",       name: "العربية (الإمارات)",      asset: "ic_flag_uae"),
    .init(id: "en-GB",       name: "English",                 asset: "ic_flag_uk"),
    .init(id: "uk",          name: "Українська",              asset: "ic_flag_ukraine"),
    .init(id: "vi",          name: "Tiếng Việt",              asset: "ic_flag_vietnam"),
]
