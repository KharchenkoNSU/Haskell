set -u

FAILS=0
TOTAL=0
RUN_RC=0
SB=""
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

report_fail() { echo "  FAIL: $1"; FAILS=$((FAILS + 1)); }
report_ok()   { echo "  ok:   $1"; }

build() {
  local t="$1"
  mkdir -p "$WORK/bin"
  if ! ghc -v0 -O0 -outputdir "$WORK/obj/$t" -o "$WORK/bin/$t" "$ROOT/$t.hs" >"$WORK/compile_$t.log" 2>&1; then
    echo "  == $t.hs: ОШИБКА КОМПИЛЯЦИИ"
    sed -n '1,20p' "$WORK/compile_$t.log"
    FAILS=$((FAILS + 1))
    return 1
  fi
}

run_task() {
  local t="$1" input="$2" inname="${3:-L1.html}"
  SB="$WORK/sandbox"
  rm -rf "$SB"
  mkdir -p "$SB"
  cp "$input" "$SB/$inname"
  ( cd "$SB" && "$WORK/bin/$t" ) >"$SB/stdout.txt" 2>"$SB/stderr.txt"
  RUN_RC=$?
}

check_file() {
  local t="$1" name="$2" input="$3" expected="$4" outfile="$5" inname="${6:-L1.html}"
  TOTAL=$((TOTAL + 1))
  run_task "$t" "$input" "$inname"
  if [ "$RUN_RC" -ne 0 ]; then
    report_fail "$name: программа завершилась с ошибкой (код $RUN_RC)"
    sed -n '1,10p' "$SB/stderr.txt"
    return
  fi
  if [ ! -f "$SB/$outfile" ]; then
    report_fail "$name: не создан файл $outfile"
    return
  fi
  if diff -u "$expected" "$SB/$outfile" >"$WORK/diff.log" 2>&1; then
    report_ok "$name"
  else
    report_fail "$name: вывод не совпал с эталоном"
    sed -n '1,40p' "$WORK/diff.log"
  fi
}

check_stdout() {
  local t="$1" name="$2" input="$3" expected="$4"
  TOTAL=$((TOTAL + 1))
  run_task "$t" "$input"
  if [ "$RUN_RC" -ne 0 ]; then
    report_fail "$name: программа завершилась с ошибкой (код $RUN_RC)"
    sed -n '1,10p' "$SB/stderr.txt"
    return
  fi
  if diff -u "$expected" "$SB/stdout.txt" >"$WORK/diff.log" 2>&1; then
    report_ok "$name"
  else
    report_fail "$name: stdout не совпал с эталоном"
    sed -n '1,40p' "$WORK/diff.log"
  fi
}


cat > "$WORK/fix1.html" <<'FIX1_EOF'
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Пример</title>
</head>
<body>
  <p>Сравнение: 1 < 2, а 5 &gt; 3.</p>
  <a href="https://example.com/">ссылка</a>
</body>
</html>
FIX1_EOF
printf '15\n' > "$WORK/exp1_base.txt"
: > "$WORK/empty.html"
printf '0\n' > "$WORK/exp1_empty.txt"

cat > "$WORK/fix2_base.txt" <<'FIX2_EOF'
s01
s02
s03
s04
s05
s06
s07
s08
s09
s10
FIX2_EOF
printf 's03\ns06\ns09\n' > "$WORK/exp2_base.txt"
printf 's01\ns02\n' > "$WORK/fix2_short.txt"
: > "$WORK/exp2_short.txt"
: > "$WORK/fix2_empty.txt"
: > "$WORK/exp2_empty.txt"

cat > "$WORK/fix3.html" <<'FIX3_EOF'
<!DOCTYPE html>
<html>
<body>
  <p>Ссылки: <a href="https://example.com/one">первая</a> и <a class="ext" href="https://example.com/two">вторая</a>.</p>
  <a href="https://example.org/путь/к-странице">кириллица в пути</a>
  <a class="ru" href="https://пример.испытание/страница?язык=ru">кириллический домен и запрос</a>
  <area href="https://example.org/a">
  <a data-href="https://example.org/b">не ссылка</a>
  <a href="http://not-https.example.com/c">не https</a>
  <A HREF="https://example.com/UPPER">регистр</A>
  <a
     id="multi"
     href="https://example.com/multiline">в несколько строк</a>
  <a href="https://example.com/empty"></a>
</body>
</html>
FIX3_EOF
cat > "$WORK/exp3_base.txt" <<'EXP3_EOF'
https://example.com/one
https://example.com/two
https://example.org/путь/к-странице
https://пример.испытание/страница?язык=ru
https://example.com/UPPER
https://example.com/multiline
https://example.com/empty
EXP3_EOF
cat > "$WORK/fix3_none.html" <<'FIX3N_EOF'
<html><body><p>Ссылок здесь нет.</p></body></html>
FIX3N_EOF
: > "$WORK/exp3_none.txt"
cat > "$WORK/fix3_ru.html" <<'FIX3RU_EOF'
<html><body>
<a href="https://пример.испытание/один">раз</a>
<a href="https://example.org/два/три">два</a>
</body></html>
FIX3RU_EOF
cat > "$WORK/exp3_ru.txt" <<'EXP3RU_EOF'
https://пример.испытание/один
https://example.org/два/три
EXP3RU_EOF

cat > "$WORK/fix4.html" <<'FIX4_EOF'
<!DOCTYPE html>
<html>
<head><title>Т</title></head>
<body>
  <h1>Первый</h1>
  <h2 class="x">Второй с атрибутом</h2>
  <H3>Третий в верхнем регистре</H3>
  <h4>Четвёртый
заголовок через перенос</h4>
  <h5>  Пятый с пробелами  </h5>
  <h6>Шестой</h6>
  <h2>Незакрытый заголовок
  <p>Текст</p>
</body>
</html>
FIX4_EOF
cat > "$WORK/exp4_base.txt" <<'EXP4_EOF'
Первый
Второй с атрибутом
Третий в верхнем регистре
Четвёртый заголовок через перенос
Пятый с пробелами
Шестой
EXP4_EOF
cat > "$WORK/fix4_none.html" <<'FIX4N_EOF'
<html><body><p>Заголовков здесь нет.</p></body></html>
FIX4N_EOF
: > "$WORK/exp4_none.txt"

cat > "$WORK/fix5_task4.txt" <<'FIX5_EOF'
Первая строка с русским текстом
Second line: English 123
Третья: ё Ё й Й ж Ж
Четвёртая: цифры 0123456789 и знаки ! ? , . : ;
Пятая строка: АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ
Шестая строка: абвгдежзийклмнопрстуфхцчшщъыьэюя
FIX5_EOF
if ! iconv -f UTF-8 -t CP866 "$WORK/fix5_task4.txt" > "$WORK/exp5_base.txt" 2>"$WORK/iconv.log"; then
  echo "ПРЕДУПРЕЖДЕНИЕ: не удалось построить эталон CP866:" >&2
  sed -n '1,5p' "$WORK/iconv.log" >&2
fi
: > "$WORK/fix5_empty.txt"
: > "$WORK/exp5_empty.txt"


echo "== Сборка =="
for t in task1 task2 task3 task4 task5; do
  if build "$t"; then echo "  ok:   $t.hs"; else echo "  FAIL: $t.hs (см. лог выше)"; fi
done

echo
echo "== Задача 1: количество символов '<' (результат в stdout) =="
if [ -x "$WORK/bin/task1" ]; then
  check_stdout task1 "базовый документ" "$WORK/fix1.html"  "$WORK/exp1_base.txt"
  check_stdout task1 "пустой файл"      "$WORK/empty.html" "$WORK/exp1_empty.txt"
else
  echo "  (пропущено: task1 не собран)"
fi

echo
echo "== Задача 2: каждая третья строка, начиная с третьей =="
if [ -x "$WORK/bin/task2" ]; then
  check_file task2 "10 строк"          "$WORK/fix2_base.txt"  "$WORK/exp2_base.txt"  "Task2.txt"
  check_file task2 "меньше трёх строк" "$WORK/fix2_short.txt" "$WORK/exp2_short.txt" "Task2.txt"
  check_file task2 "пустой файл"       "$WORK/fix2_empty.txt" "$WORK/exp2_empty.txt" "Task2.txt"
else
  echo "  (пропущено: task2 не собран)"
fi

echo
echo "== Задача 3: URL из ссылок <a href=\"https://...\" =="
if [ -x "$WORK/bin/task3" ]; then
  check_file task3 "базовый документ (с ловушками)" "$WORK/fix3.html"      "$WORK/exp3_base.txt"  "Task3.txt"
  check_file task3 "только не-ASCII ссылки"         "$WORK/fix3_ru.html"   "$WORK/exp3_ru.txt"    "Task3.txt"
  check_file task3 "ссылок нет"                     "$WORK/fix3_none.html" "$WORK/exp3_none.txt"  "Task3.txt"
else
  echo "  (пропущено: task3 не собран)"
fi

echo
echo "== Задача 4: заголовки h1-h6, один в строке =="
if [ -x "$WORK/bin/task4" ]; then
  check_file task4 "базовый документ (с переносами)" "$WORK/fix4.html"      "$WORK/exp4_base.txt"  "Task4.txt"
  check_file task4 "заголовков нет"                  "$WORK/fix4_none.html" "$WORK/exp4_none.txt"  "Task4.txt"
else
  echo "  (пропущено: task4 не собран)"
fi

echo
echo "== Задача 5: перекодировка Task4.txt в CP866 (Task5.txt) =="
if [ -x "$WORK/bin/task5" ]; then
  check_file task5 "базовый файл (кириллица и латиница)" "$WORK/fix5_task4.txt" "$WORK/exp5_base.txt"  "Task5.txt" "Task4.txt"
  check_file task5 "пустой файл"                         "$WORK/fix5_empty.txt" "$WORK/exp5_empty.txt" "Task5.txt" "Task4.txt"
else
  echo "  (пропущено: task5 не собран)"
fi

echo
if [ "$FAILS" -eq 0 ]; then
  echo "ВСЕ ПРОВЕРКИ ПРОЙДЕНЫ ($TOTAL/$TOTAL)"
  exit 0
fi
echo "ПРОВАЛОВ: $FAILS из $TOTAL проверок"
exit 1
