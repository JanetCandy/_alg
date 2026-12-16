# 蒙地卡羅隨機法與數值微積分（Monte Carlo & Numerical Calculus）


## 專案概述

本專案實作單變數與 $n$ 變數的數值微分、數值積分與蒙地卡羅隨機法，包含 1 維、2 維、5 維與 100 維的測試範例（目標函數為 $f(x) = x_1^2 + \dots + x_n^2$，積分區間為 `[0, 1]^n`，解析解為 $\frac{n}{3}$）。

## 功能說明

1. **單變數數值微分與積分**
   - `num_diff_1d(f, x, h)`：以中心差分法計算單變數函數一階導數。
   - `num_integrate_1d(f, low, high, steps)`：以複合梯形法計算單變數定積分。
2. **單變數蒙地卡羅積分**
   - `mc_integrate_1d(f, low, high, samples, seed)`：以均勻隨機抽樣估計單變數定積分。
3. **n 變數數值微分（梯度）與積分（超體積）**
   - `num_gradient_nd(f, x, h)`：逐維度中心差分計算梯度向量 $\nabla f(x)$。
   - `num_hypervolume_nd(low, high, steps_per_dim)`：計算超矩形區域的超體積。
4. **n 變數蒙地卡羅積分（超體積）**
   - `mc_hypervolume_nd(low, high, inside_fn, samples, seed)`：在包圍盒內隨機取樣，計算指定區域（如單位球）或超矩形的超體積。
5. **黎曼積分法做 n 變數積分**
   - `integral(f, low, high, steps_per_dim, max_grid_points)`：依 `low` 與 `high` 長度決定維度 $n$，以中點黎曼和計算積分；高維（如 $n = 100$）網格點數呈指數成長（維度災難），設有上限保護避免記憶體或時間爆炸。
6. **蒙地卡羅法做 n 變數積分**
   - `mc_integral(f, low, high, samples, seed)`：在 `[0, 1]^n` 隨機取樣估計 $f(x) = x_1^2 + \dots + x_n^2$ 在 1、2、5、100 維的積分值。

## 環境與執行方式

* 環境需求：Python 3.10 以上（僅使用標準函式庫 `math`、`random`、`typing`）。
* 執行測試程式：

```bash
python main.py