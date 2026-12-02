# 我看懂了 Lean 證明什麼？為何那樣就算證明完畢！

> 本筆記以 [`lean-minilib`](https://github.com/ccc-lean/lean-minilib/) 的核心模組 `Minilib/Logic.lean` 為剖析對象，結合互動式書籍與 Lean 4 官方手冊，整理我對 Lean 4 形式化證明的理解與驗證邏輯。

---

## 一、 我看懂了 Lean 證明什麼？

Lean 既是**證明助理（Proof Assistant）**，也是**依值型別（Dependent Type）程式語言**。初看 Lean 程式碼時，容易用寫一般程式的直覺去猜測它在「計算數值」或「跑流程控制」；但實際讀懂 `Logic.lean` 後，我發現 **Lean 證明的本質不是計算數值，而是在型別系統中「構造（Construct）出一個符合目標型別的合法物件」**。

### 1. 命題即型別，證明即程式（Curry–Howard 對應）

在 Lean 裡，數學命題與程式型別是一體兩面的：

| 數學邏輯世界 | Lean 程式世界 | 構造與操作方式 |
| :--- | :--- | :--- |
| 一個命題 $P$ | 一個型別 `P : Prop` | `p : Prop` |
| 命題 $P$ 的證明 | 屬於型別 `P` 的一個值（實例） | `hp : p` |
| 蘊含 $p \to q$ | 函數型別 `p → q` | `fun hp => ...`（輸入 `p`，吐出 `q`） |
| 否定 $\neg p$ | 函數型別 `p → False` | 餵給它 `p` 的證明，它吐出矛盾 `False` |
| 合取 $p \wedge q$ | 序對 / 結構體 `And p q` | `⟨a, b⟩`（可用 `.left` 與 `.right` 拆箱） |
| 析取 $p \vee q$ | 標籤聯集 `Or p q` | `Or.inl a` 或 `Or.inr b`（無投影，須用 `cases` 拆開） |
| 全稱量詞 $\forall x, P(x)$ | 依值函數 `(x : α) → P x` | 輸入任意 `x`，輸出 `P x` 的證明 |
| 存在量詞 $\exists x, P(x)$ | 依值序對 `Exists P` | 見證者 `x` 加上 `P x` 的證明（須用 `Exists.elim` 取出） |
| 矛盾 $\bot$ | 空型別 `False` | **沒有任何建構子（Constructor）的型別** |

### 2. 核心觀念：`¬` 與 `→` 其實都是函數

看懂 `Logic.lean` 證明的關鍵只有一句話：

> **在 Lean 裡，「否定 `¬`」和「蘊含 `→`」其實都是函數。**

Lean 核心對 `Not` 的定義就是：

```lean
def Not : Prop → Prop := fun a => a → False