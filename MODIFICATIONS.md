# Изменения относительно colordwm

Исходник: [suborned/colordwm](https://github.com/suborned/colordwm), коммит `1b1fafa` (GPL-3.0).
Изменил: scp-oss, 2026-12-24. Изменён один файл — `src/lutdwm/dllmain.cpp` (в начале файла пометка); добавлены `src/lutdwm/build.cmd` и `src/lutdwm/minhook` (MinHook, BSD-2, см. LICENSE-THIRD-PARTY) для сборки без vcpkg.

Что изменено (поддержка Windows 11 26H1, сборка 28000):
- сигнатура `COverlayContext::Present` для 28000 (кадр 0x98, загрузка r12);
- сигнатура `COverlayContext::IsCandidateDirectFlipCompatible` (push-пролог);
- `m_dwOverlayTestMode` ищется через место `cmp [rip+x], 5` (`OverlaysEnabled` встроена);
- задний буфер: `vt[26]` вместо `vt[24]` (на 28000 `vt[24]` = `SetHardwareProtection`);
- область вывода: `COverlayContext+0x38` → `vt[32]()` → RECT по `+0x28`;
- диагностика в лог: формат заднего буфера и список LUT (строки `XS diag`).

Тот же набор изменений одним файлом — `patches/colordwm-1b1fafa-win11-28000.patch`.
