# colordwm-26h1

Поправка цвета в HDR для **Windows 11 26H1 (сборка 28000)**: системная 3D-LUT поверх всего рабочего стола через [colordwm](https://github.com/suborned/colordwm) (форк dwm_lut), которая из коробки на 28000 не работает.

Сделано под монитор **Titan Army 27A6MR** (mini-LED) + **Radeon RX 7700 XT** по DisplayPort: в HDR весь рабочий стол желтит/оранжевит на любой Windows 11 (24H2/25H2/26H1), на Windows 10 нормально. Профили ICC/MHC2 на 26H1 удалённо и вручную не помогли — помогла LUT в DWM.

## Что здесь

| Папка | Что |
|---|---|
| `bin/dwm_lut.dll` | собранная библиотека colordwm с поддержкой 28000 (sha256 в `SHA256SUMS.txt`) |
| `src/` | **полный исходник** colordwm с изменениями для 28000 (из него собрана `bin/dwm_lut.dll`) |
| `src/lutdwm/build.cmd` | сборка dll в VS 2022: запустить из папки `src/lutdwm` (cl + MinHook из исходников, без vcpkg) |
| `patches/colordwm-1b1fafa-win11-28000.patch` | те же изменения одним патчем к colordwm `1b1fafa` |
| `MODIFICATIONS.md` | что и когда изменено (требование GPL-3.0) |
| `lut/titan-27a6mr-user.cube` | поправка, подобранная на глаз владельцем монитора (тёмные тона без оранжевого) |
| `lut/titan-27a6mr-base.cube` | исходная поправка (белый к синему, тёмные чуть синее) |
| `lut/mklut3.py` | генератор своих LUT: гамма 2.2 для SDR-диапазона + гейны R/G/B для светлых и тёмных |
| `scripts/install-watch.ps1` | автозапуск: поправка включается при входе и при включении HDR, выключается без HDR |
| `scripts/dwm-tweaks.reg` | чтобы поправка не слетала в полноэкранных окнах (откат — `dwm-tweaks-undo.reg`) |

## Что изменено в colordwm для 28000

- новые сигнатуры `COverlayContext::Present` (кадр 0x98 + загрузка r12) и `IsCandidateDirectFlipCompatible` (push-пролог);
- `OverlaysEnabled` на 28000 встроена — `m_dwOverlayTestMode` ищется через место `cmp [rip+x], 5`;
- задний буфер: на 28000 `vt[24]` — это `SetHardwareProtection`, `GetPhysicalBackBuffer` переехал в `vt[26]`;
- область вывода: `COverlayContext+0x38` → `vt[32]()` → RECT по смещению `+0x28`.

Окна на весь экран в режиме independent flip обходят DWM — поэтому `dwm-tweaks.reg`.

## Установка

1. Скачайте [colordwm](https://github.com/suborned/colordwm/releases) и распакуйте, например, в `Рабочий стол\colordwm`.
2. Замените в этой папке `dwm_lut.dll` на `bin/dwm_lut.dll` отсюда.
3. Положите туда `.cube` из `lut/`. В `DwmLutGUI.exe` выберите монитор → **HDR LUT** → файл → **Apply** (нужны права администратора).
4. Импортируйте `scripts/dwm-tweaks.reg` и перезагрузитесь (или перезапустите `dwm.exe`).
5. Автозапуск: `powershell -ExecutionPolicy Bypass -File scripts\install-watch.ps1` (папку colordwm можно указать `-Dir`).

Откат: в DwmLutGUI — **Disable**; `install-watch.ps1 -Remove`; `dwm-tweaks-undo.reg`.

## Своя поправка

```sh
python3 lut/mklut3.py ИМЯ НИТ_SDR rW gW bW rD gD bD
# пример (как titan-27a6mr-user): python3 lut/mklut3.py my 450 1.72 1.73 1.8 1 0.91 1.3
```

`W` — множители R/G/B для светлых (белый SDR), `D` — для тёмных (10–25 % серого), между ними плавный переход. `НИТ_SDR` — яркость белого SDR в Windows (ползунок «Яркость SDR-контента»), участвует только в расчёте гаммы.

## Риски

colordwm внедряется в `dwm.exe`. На неподдержанной сборке Windows он просто не включится (смотрите `dwm.log` в папке colordwm). Если рабочий стол повёл себя странно — **Disable** в GUI или перезапуск `dwm.exe`.

## Лицензия

**GPL-3.0** — производная работа от [colordwm](https://github.com/suborned/colordwm) (© его авторы), текст в `LICENSE`. Изменения описаны в `MODIFICATIONS.md`. MinHook — BSD-2, `LICENSE-THIRD-PARTY`. Программа поставляется без каких-либо гарантий.
