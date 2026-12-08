-- KokaKola v0.1 additions, distributed under Apache-2.0 (see LICENSE).
-- Opt-in lexical dialect; canonical Koka semantics are deliberately unchanged.
module Syntax.KK (kkMode, kkLexemes, kkVocabulary) where

import qualified Data.ByteString.Char8 as B
import qualified Data.Map.Strict as M
import Common.Name (Name, nameStem, newName, isQualified, isLocallyQualified)
import Common.Range (Source, sourceBString)
import Syntax.Lexeme (Lexeme(..), Lex(..))

-- ASCII marker on the first physical line only. A CRLF is accepted.
-- Keeping .kk files allows upstream module loading and caching.
kkMode :: Source -> Bool
kkMode source =
  B.unpack (B.takeWhile (/= '\n') (sourceBString source)) `elem`
    ["// kk:cvnss4.0", "// kk:cvnss4.0\r"]

-- Frozen converter 5.0.0-audit-safe vocabulary: (CQN, KK, Koka, class).
-- Multi-syllable terms use hyphens; constructors retain initial capitalization.
kkVocabulary :: [(String, String, String, String)]
kkVocabulary =
  [ ("hàm", "haml", "fun", "keyword")
  , ("giá trị", "jaj-trir", "val", "keyword")
  , ("biến", "bilb", "var", "keyword")
  , ("nếu", "neub", "if", "keyword")
  , ("thì", "thil", "then", "keyword")
  , ("khác", "kac", "else", "keyword")
  , ("so khớp", "so-kopx", "match", "keyword")
  , ("kiểu", "ciwq", "type", "keyword")
  , ("hiệu ứng", "hiwf-ugx", "effect", "keyword")
  , ("nhập", "nhapf", "import", "keyword")
  , ("công khai", "cogy-kai", "pub", "keyword")
  , ("trả về", "traz-ved", "return", "keyword")
  , ("với", "voix", "with", "keyword")
  , ("điều khiển", "diwd-kilq", "ctl", "keyword")
  , ("mô đun", "moy-dun", "module", "keyword")
  , ("hàm ẩn", "haml-anq", "fn", "keyword")
  , ("như", "nhuo", "as", "keyword")
  , ("xử lý", "xuv-lij", "handler", "keyword")
  , ("trong", "trogp", "in", "keyword")
  , ("cấu trúc", "caub-truc", "struct", "keyword")
  , ("bí danh", "bij-zahp", "alias", "keyword")
  , ("ngoại", "wojr", "extern", "keyword")
  , ("chính", "chihj", "main", "name")
  , ("xuất dòng", "xadb-zogl", "println", "name")
  , ("số nguyên", "sob-wyly", "int", "name")
  , ("chuỗi", "chujg", "string", "name")
  , ("song song", "sogp-sogp", "parallel", "name")
  , ("tác vụ", "tac-vur", "task", "name")
  , ("chờ", "chok", "await", "name")
  , ("đặt số luồng", "dath-sob-luzd", "task-set-default-concurrency", "name")
  , ("đúng", "Dugj", "True", "constructor")
  , ("sai", "Sai", "False", "constructor")
  ]

aliases :: M.Map String (String, String)
aliases = M.fromList [(kk, (koka, cls)) | (_, kk, koka, cls) <- kkVocabulary]

unqualified :: Name -> Bool
unqualified n = not (isQualified n || isLocallyQualified n)

-- Token ranges, original source, comments, string/char literals, operators,
-- numbers, qualified references, and ordinary identifiers remain untouched.
-- Aliases are reserved in KK-mode; there is no probabilistic reverse decoding.
kkLexemes :: [Lexeme] -> [Lexeme]
kkLexemes = map translate
  where
    translate tok@(Lexeme rng lexeme) =
      case lexeme of
        LexId n | unqualified n ->
          case M.lookup (nameStem n) aliases of
            Just (k, "keyword") -> Lexeme rng (LexKeyword k "")
            Just (k, "name")    -> Lexeme rng (LexId (newName k))
            _                   -> tok
        LexCons n doc | unqualified n ->
          case M.lookup (nameStem n) aliases of
            Just (k, "constructor") -> Lexeme rng (LexCons (newName k) doc)
            _                       -> tok
        _ -> tok
