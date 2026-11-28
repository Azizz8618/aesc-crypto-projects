# Методика применения NanoLang в aesc-crypto-projects

Документ описывает воспроизводимый маршрут от исходника на NanoLang до
объектного модуля БЭСМ-6 и его проверки в эмуляторах. Это альтернативный
frontend для целочисленных учебных задач; он **не заменяет** Паскаль-Монитор,
FOREX, МАДЛЕН, БЕМШ и библиотеку `besm-crypto`.

## 1. Место инструмента в учебной среде

NanoLang порождает hosted C99/C11 (`int64_t`, `<stdint.h>`, служебные функции
времени исполнения). Мост `tools/nano2p2c/nano2p2c.py` понижает этот C до
целочисленного диалекта **P2C**, а `pas2c` (`base`) собирает модуль формата
Дубны. `pas2c` не является C11-компилятором: отдельный C11-компилятор лежит в
`besm6-new/c-compiler` и требует отдельной сборки.

```
example.nano --nanoc --target c--> program.c --nano2p2c.py--> program.p2c
   --base (pas2c)--> program.o --wrap--> program.bin --Дубна/dispak--> вывод
```

Роль моста зафиксирована в `README.md:87` и `docs/toolkit.md:181`. Он
обслуживает этапы 2 (разработка), 3 (объектный модуль, совместимый с PERSO) и
6 (испытания) по `docs/stages.md`; плановая фаза «кодирование» по
`docs/methodology.md:72-89` дополняется фазой испытаний, но не подменяет
оптимизацию по листингам и замерам (`CONTRIBUTING.md:21-23`).

| Инструмент | Что остаётся за ним |
| --- | --- |
| Паскаль-Монитор 15.1 | Реальные криптоподпрограммы, GOSTLIB, задачи пользователя (`docs/stages.md:50-57,161-165`) |
| FOREX / Фортран | Числа с плавающей точкой, порты ГРАФОР и Глиссады (`docs/toolkit.md:168`) |
| МАДЛЕН / БЕМШ | Пакетные задания, системные модули, объектные модули (`docs/toolkit.md:173-174`) |
| `besm-crypto` | ГОСТ 28147-89, хеш ГОСТ Р 34.11-94, база паролей тома 203 — эталон, а не замена (`docs/toolkit.md:16-44`) |
| dispak / Дубна / simh | Ежедневная регрессия, эталон объектных файлов, системные проверки (`docs/toolkit.md:74-132`) |

## 2. Предварительные условия и сборка

- GNU make, C99-компилятор хоста, `pkg-config libffi`, OpenSSL, Python 3
  (`nanolang/README.md:225-230`); на BSD — `gmake`.
- C++17 для сборки `base` из `base.cc`; `dubna` и `dtran` в `PATH` для `pas2c`
  (`pas2c-metamorph/README.md:7-14`).
- Для полного SIMH-контура: `tmux`; `tesseract`/`pdftoppm` не нужны — только
  подготовленные образы и SHA-закреплённый `besm6`.

Закреплённая ревизия NanoLang: `82c0f4f80`; для неё достаточно stage 1:

```sh
git clone git@github.com:Azizz8618/nanolang.git
cd nanolang
make stage1
git log -1 --format='%h %s'
# 82c0f4f80 tests: normalize legitimate producer differences in test-source-borrow-emission (#1062) (#1064)
```

Полный `make build` в этой среде останавливается на stage 2
(`nanoisa_emitter`: «I could not retain compiler and assembler inputs for
compiler_support»); для моста это не блокирующий дефект, так как используется
только `bin/nanoc` stage 1.

## 3. Воспроизводимый маршрут

Переменные `NANOLANG`, `PAS2C`, `NANOC`, `DUBNA` переопределяют пути по
умолчанию (`tools/nano2p2c/README.md:124-127`, `run-e2e.sh:8-11`).

```sh
cd /home/azizz/Yandex.Disk/aesc-crypto-projects

# 1. NanoLang -> C
./nanolang/bin/nanoc --target c tools/nano2p2c/examples/arith.nano -o program.c

# 2. C -> P2C
python3 tools/nano2p2c/nano2p2c.py program.c -o program.p2c

# 3. P2C -> объектный модуль Дубны
sed 's/{/<:/g;s/}/:>/g' < program.p2c > program.utxt
./base program.utxt program.o > program.compile.lst
tail -c +7 program.o > program.raw.o
./reconstruct-bin-header.py wrap --zones 16 program.raw.o program.bin
cp program.bin prog.bin        # имя ресурса Дубны — 6 символов

# 4. Готовый прогон (Дубна и dispak + сверка с нативной программой)
sh tools/nano2p2c/run-e2e.sh tools/nano2p2c/examples/arith.nano 42
```

Скрипт `run-e2e.sh` сам выполняет все шаги, сверяет вывод с эталоном и с
нативной программой, собранной тем же `nanoc`, и печатает `PASS (DUBNA)` и
`PASS (dispak)`. KOI-7 печатает заглавными, поэтому сравнение сводится к
верхнему регистру (`run-e2e.sh:66-84`). Рабочий каталог создаётся через
`mktemp -d` и не удаляется: там остаются `program.c`, `program.p2c`,
`program.o`, `run.lst` как proof-артефакты.

## 4. Поддерживаемое подмножество и контролируемые отказы

Разрешено (`tools/nano2p2c/README.md:35-58`):

- целочисленные литералы и `+`, `-`, `*`; отрицательные результаты;
- `println` целых и строковых литералов (литерал непосредственно в `printf`);
- прямые и взаимные вызовы посредством `if/else`;
- локальные объявления с инициализаторами, циклы `while` без глобального
  состояния;
- преобразование типов C→P2C: `int64_t`/`size_t`→`int`, `uintN_t`→`unsigned`,
  `INT64_C(7)`→`7`, `%lld`→`%d`, `nano_cb_N_entry`→`nano_entry`.

Отказы (`nano2p2c.py`, `README.md:60-81`) — корректный результат, а не ошибка
конвейера: `double`/`float`; строковые величины (`const char *`), агрегаты,
`void *`; host runtime (`malloc`, `free`, `atexit`, `snprintf`), `fopen`/`dlopen`;
`strlen`; диагностика `assert` (`fprintf`/`exit`); неопределённые хелперы
`nano_cb_*`; литералы вне 41-битного знакового диапазона. Каждый отказ даёт
код 1 и **не выпускает модуль**, например:

```
nano2p2c: I refuse 'strlen': P2C strlen needs an explicit assembler declaration I do not emit
nano2p2c: I refuse 'fprintf': assert diagnostics use host I/O absent from the integer P2C subset
nano2p2c: I refuse 1099511627776: it exceeds P2C's 41-bit signed range
```

Не подтверждено эталонами: `/`, `%`, побитовые операции, массивы, таблицы
замен, 32-битная модульная арифметика ГОСТ. Полный шифр С48/ГОСТ 28147-89
таким мостом не реализуется; эти задачи остаются на Паскале/БЕМШ.

## 5. Корпус тестов

Базовые шесть эталонов (`sh run-e2e.sh <example> <expected>`):

| Пример | Ожидаемая выдача |
| --- | --- |
| `arith.nano` | `42` |
| `arith2.nano` | `7`, `42` |
| `negative.nano` | `-7` |
| `mutual.nano` | `100` |
| `while_sum.nano` | `15` |
| `strings.nano` | `HELLO FROM NANO2P2C` |

Криптографические эталоны целочисленных примитивов (`sh run-crypto-tests.sh`):

| Пример | Примитив | Выдача |
| --- | --- | --- |
| `crypto_modadd.nano` | сложение с свёрткой по 256 — модель сложения по модулю 2^32 в ГОСТ 28147-89 | `44`, `70` |
| `crypto_rotate.nano` | циклический сдвиг 4-битного слова — модель вращения в раунде С48 | `10`, `9` |
| `crypto_sbox.nano` | таблица замен 4×2 бита через `if/else` | `3`, `1` |
| `crypto_xor.nano` | XOR 4-битных слов через `a+b-2ab` | `13`, `0` |

Проверка:

```sh
cd tools/nano2p2c
sh run-crypto-tests.sh
PASS crypto_modadd
PASS crypto_rotate
PASS crypto_sbox
PASS crypto_xor
4 passed, 0 failed
```

## 6. Ворота приёмки

1. Все десять примеров проходят в Дубне **и** dispak;/base six — обязательный минимум по `README.md:96-122`, четыре крипто — дополнительный корпус.
2. Негативные прогоны: отказы из раздела 4 завершаются кодом 1 без модуля.
3. Синтаксис: `python3 -m py_compile nano2p2c.py`, `sh -n run-e2e.sh`, `sh -n run-crypto-tests.sh`.
4. Полный пакет dispak: `cd ~/Yandex.Disk/dispak/build && make test` → `100% tests passed, 0 tests failed out of 52`; ручной агрегатор `sh run-all-tests.sh` → `Пройдено: 51, ошибок: 0`. Расхождение 51/52 объясняется тестом `stdin-eof` (`docs/emulator-workflow.md:319-320`).
5. `pas2c`: `cd ~/pas2c-metamorph && ./dispak/runtests.sh -work` → `Total: 182  Passed: 182  Failed: 0  Skipped: 0`.
6. Свежая пересборка `base` из `base.cc` (C++17) и повтор e2e: `FRESH_BASE_SHA=494eee6a…`.
7. Побайтная сверка выдач с эталонами после нормализации регистра KOI-7 (`CONTRIBUTING.md:24-25,60`).

Важная оговорка окружения: `build/dispak` должен использовать рабочие копии томов из `~/.besm6`; стоковые `/usr/local/share/besm6` дают три известных отказа (`librefer-2048`, `librefer-2053`, `stat`). Эталонные тома не изменяются.

## 7. PERSO и simh (расширенный контур)

Рабочая директория SIMH-стенда проекта — `~/Yandex.Disk/simh`, постоянный
набор скриптов и образов — `~/Yandex.Disk/simh/nano2p2c-simh/`. Колода
`p2c_only_perso.b6` содержит **только** `*PERSO:413600`: `PASHELP`, `PASCOMPL`,
`CCOM` и libc находятся в PERSO-библиотеке зон `3600..3627₈` тома 2348.
Источник `PASHELP` — системная библиотека `/*PASCAL` на диске 2148, зона
`440₈` (`pascal-re/PERSO.md`). Подробности — `docs/pashelp-in-perso.md`.

Текущая контрольная сумма рабочего тома:

```
e3db03178cb4ab29e03dcddb977d5074412df74e11cecf13e6d24d281886ff38  ~/.besm6/2348
be23632c85a231ce643aedaad77a35e054b1c217ba92f81f8207db7e65611960  /usr/local/share/besm6/2348
```

SIMH-прогон использует SHA-закреплённый `besm6` (`d058305796bcd0aa`),
изолированный tmux и `flock`. Известные причины прежних отказов: LUN 45
отображается на md41, потому что служебные слова рабочего 2348 содержат метку
`2048`; ранняя колода без `,CONT` теряла `PASHELP`; заголовки зон, записанные
пакетным dispak, не принимаются полной ОС и требуют пересборки через
`make_simh_image.py`.

Скрипт `tools/nano2p2c/run-simh-tests.sh` прогоняет все десять примеров через
этот стенд и сравнивает выдачу АЦПУ с ожидаемой. Постоянная рабочая
директория стенда — `~/Yandex.Disk/simh/nano2p2c-simh/` (переопределяется
переменной `SIMH_WS`). Результат полного прогона:

```
PASS SIMH arith
PASS SIMH arith2
PASS SIMH negative
PASS SIMH mutual
PASS SIMH while_sum
PASS SIMH strings
PASS SIMH crypto_modadd
PASS SIMH crypto_rotate
PASS SIMH crypto_sbox
PASS SIMH crypto_xor
10 passed, 0 failed
```

Таким образом каждый эталон подтверждён в трёх средах: нативная программа
NanoLang, Дубна/dispak и полная ОС ДИСПАК под simh с PERSO-библиотекой в
зоне `3600₈`.

Драйвер с фиксированными паузами (~20 с на загрузку и ~40 с на задание)
медленный; в re-forex для этого есть `simh/BESM6/UVU/expect.ini` с
регулируемыми счётчиками `send after=…` / `step …`. Дальнейшая оптимизация —
event-driven ожидание и один SIMH-сеанс на всю серию колод.

## 8. Разделение труда и учебная задача

1. **NanoLang** задаёт однозначный исходник с обязательными `shadow`-тестами.
2. **nano2p2c** понижает C до P2C и отказывается от неподтверждённой семантики.
3. **pas2c** компилирует P2C; его 182 теста — ворота компилятора, а не NanoLang.
4. **besm-crypto** остаётся эталоном ГОСТ и хеша (`docs/stages.md:140-154`).
5. **dispak/Дубна/simh** — сверка и регрессия.

Рекомендуемая задача студента: воспроизвести шесть эталонов, написать малую
целочисленную функцию с `shadow`-тестами, продемонстрировать контролируемый
отказ, собрать модуль и прогнать его под Дубной и dispak, сверить с эталоном
ГОСТ на Паскале, заполнить чек-лист регрессии.

Запрещено утверждать: «мы компилируем C11 на БЭСМ-6», «NanoLang — ядро ОС»,
«работает freestanding runtime NanoLang», «NanoLang заменяет Паскаль/FOREX/
МАДЛЕН/besm-crypto», «прошли все тесты» без dispak 51 и pas2c 182.

## 9. Передача изменений

Если работа выполняется офлайн, к запросу на включение прилагается связка git
bundle: «если изменение готовится офлайн, к запросу прилагается связка git
bundle» (`CONTRIBUTING.md`, п. 1 «Сдача», и `docs/git-bundle.md`). В связку
включаются `tools/nano2p2c/` и обновлённые документы; обязательны
`git bundle verify`, фиксация `sha256sum` и диапазона коммитов. Proof-артефакты
из `mktemp -d`, образы томов, ключи и таблицы замен связками не передаются;
изменения тома 2348 оформляются отдельно по `docs/disk-2348.md` с резервной
копией и побайтовой сверкой.
