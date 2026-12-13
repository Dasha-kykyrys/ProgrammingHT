program Integral;
uses crt;

var
  a, b, h, curr, accur: real; 
  choice: integer; 
  key: char;

procedure DrawMenu(item:integer; a,b,h,curr,accur:real);
//Вывод меню
begin
  clrscr;
  writeln('Вычисление площади фигуры методом средних прямоугольников');
  writeln('=== Текущие данные ===');
  writeln('Текущие параметры a и b: a = ', a, ',  b = ', b);
  writeln('Текущий шаг: h = ', h);
  writeln('Текущая сохранённая площадь по методу = ', curr);
  writeln('Текущая сохранённая точная площадь = ', accur);
  writeln;

  writeln('=== Меню ===');
  write('1. Ввести параметры'); if item = 1 then writeln(' <') else writeln;
  write('2. Ввести шаг интегрирования'); if item = 2 then writeln(' <') else writeln;
  write('3. Вывести информацию о функции и корне'); if item = 3 then writeln(' <') else writeln;
  write('4. Численный расчёт методом средних прямоугольников'); if item = 4 then writeln(' <') else writeln;
  write('5. Расчёт точного значения'); if item = 5 then writeln(' <') else writeln;
  write('6. Оценка абсолютной и относительной погрешности'); if item = 6 then writeln(' <') else writeln;
  write('7. Выход'); if item = 7 then writeln(' <') else writeln;
end;

function f(x: real): real;
// Функция кривой
begin
    f := 2 * x * x * x + x * x + 2 * x + 10;
end;

function PrimF(x: real): real;
// Первообразная функции
begin
  PrimF := 1/2 * x * x * x * x + 1/3 * x * x * x + x * x + 10 * x;
end;

function GetRoot(a,b:real):real;
var  left, right, fl, fm, root: real;
    i: integer;
begin
    left := a; right := b; // гранички
    fl := f(left); 
    for i := 1 to 60 do
    begin
        root := (left + right) / 2; 
        fm  := f(root); // значение в серединке
        if fl * fm <= 0 then right := root // сдвигаемся правого
        else begin left := root; fl := fm; end; // сдиг левого
    end;
    GetRoot := (left + right) / 2;
end;

procedure FunctionInfo(a,b:real);
// Вывод информации о функции
var key: char;
root: real;
begin
  clrscr;
  writeln('Информация о функции и корне:');
  writeln('f(x) = 2x^3 + x^2 + 2x + 10');
  writeln;

  if f(a) * f(b) <= 0 then
  begin
    root := GetRoot(a,b);
    writeln('Корень: x = ', root);
  end
  else writeln('Корень не найден.');

  writeln('Нажмите Enter, чтобы вернуться...');
  repeat key := readkey until key = #13;
end;

function CalcMethod(a, b, h: real): real;
// Вычисление площади по методу
var
  n, i: integer;
  hh, x, s: real;
begin
  n := Round((b - a) / h); // кол-во шагов
  if n < 1 then n := 1;
  hh := (b - a) / n; // снова шаг для точности
  s := 0;
  for i := 0 to n - 1 do
  begin
    x := a + hh * i + hh / 2; // высота в середине отрезка, метод средних
    if f(x) > 0 then s := s + f(x); // так как учитывается Oy положительная, что ниже не учитыв
  end;
  CalcMethod := s * hh; 
end;

procedure ReadValidData(var value: real);
// Валидация вводимых данных
var
  s: string;
  code: integer;
begin
    repeat
        readln(s);
        Val(s, value, code); // ошибка ввода получ
        if code <> 0 then write('Ошибка. Введите число: ');
    until code = 0;
end;

procedure GetAB(var a, b: real);
begin
    repeat
        clrscr;
        write('Введите нижний предел a: '); ReadValidData(a);
        write('Введите верхний предел b: '); ReadValidData(b);
        if (a >= b) then 
            begin
                writeln('Нижний предел не может быть больше.');
                writeln('Нажмите Enter...');
                repeat key := readkey until key = #13;
            end;
    until a < b;
end;

procedure GetH(var h, a, b: real);
begin
    repeat
        clrscr;
        write('Введите шаг интегрирования h: '); ReadValidData(h);
        if h <= 0 then 
            begin
                writeln('Шаг не может быть нулём или отрицательным.');
                writeln('Нажмите Enter...');
                repeat key := readkey until key = #13;
            end
        else if (b - a) / h > 10000000 then
        begin
            writeln('Увеличте h.');
            writeln('Нажмите Enter...');
            repeat key := readkey until key = #13;
        end;
    until (h > 0) and ((b - a) / h <= 10000000);
end;

function AccurateValue(a,b:real):real;
var root:real;
// Точное значение
begin
  if f(a) * f(b) >= 0 then
  begin
    if f(a) >= 0 then
      AccurateValue := PrimF(b) - PrimF(a)   
    else
      AccurateValue := 0; // Опять учёт того, что берёт только полож Oy
  end
  else
  begin
    root := GetRoot(a,b);
    if f(a) > 0 then
      AccurateValue := PrimF(root) - PrimF(a)
    else
      AccurateValue := PrimF(b) - PrimF(root);
  end;
end;

procedure CalculateError(var curr, accur: real);
// Вычисление погрешности
  var absErr, relErr: real;
begin
  clrscr;
  absErr := Abs(accur - curr);
  if accur <> 0 then relErr := absErr / Abs(accur) * 100
  else relErr := 0;

  writeln('Абсолютная погрешность: ', absErr);
  writeln('Относительная погрешность: ', relErr, ' %');
  writeln('Нажмите Enter, чтобы вернуться...');
  repeat key := readkey until key = #13;
end;

///Основная программа///
begin
  a := 0;
  b := 1;
  h := 2;
  choice := 1;
  curr := 0;
  accur := 0;

  while True do
    begin
    DrawMenu(choice,a,b,h,curr,accur);
    key := readkey;

    case key of
      #38: // Стрелка вверх
        begin if choice > 1 then choice -= 1 else choice := 7; end;
      #40: // Стрелка вниз
        begin if choice < 7 then choice += 1 else choice := 1; end;
    end;

    if key = #13 then
        case choice of
        1: GetAB(a, b);
        2: GetH(h, a, b);
        3: FunctionInfo(a,b);
        4: if (b - a) / h > 10000000 then 
            begin writeln('Слишком много шагов: уменьшите b или увеличьте h.');
                writeln('Нажмите Enter...');
                repeat key := readkey until key = #13;
            end
            else begin clrscr; curr := CalcMethod(a, b, h); 
                    writeln('Решение: ', curr);
                    writeln('Нажмите Enter...');
                    repeat key := readkey until key = #13;
                  end;
        5: begin clrscr; accur := AccurateValue(a, b); 
              writeln('Точное решение: ', accur);
              writeln('Нажмите Enter...');
              repeat key := readkey until key = #13;
            end;
        6: if ((curr = 0) and (accur = 0)) then 
            begin 
                writeln('Сперва надо найти площадь по методу и её точное значение.');
                writeln('Нажмите Enter...');
                repeat key := readkey until key = #13;
            end
            else CalculateError(curr, accur);
        7: begin writeln('Программа завершена.'); break; end;
        end;
    end;
end.
