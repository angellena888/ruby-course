# Задача: розрізати пиріг з родзинками
# Кожен шматок - прямокутник з однією родзинкою, площа шматків однакова.
# Родзинка - символ "о"

# Перевіряє, чи можна вирізати прямокутник:
# починається в клітинці (r, c), ширина w, висота h.
# Умова: немає вже зайнятих клітинок і рівно одна родзинка.
def check_piece(rows, used, r, c, w, h)
  raisins = 0

  h.times do |i|
    w.times do |j|
      if used[r + i][c + j]
        return false
      end
      if rows[r + i][c + j] != "."
        raisins += 1
      end
    end
  end

  raisins == 1
end

# Беремо першу вільну клітинку (зверху вниз, зліва направо)
# і пробуємо вирізати шматок, у якого це лівий верхній кут.
# Ширину пробуємо від найбільшої - так перший шматок буде найширшим.
def find_pieces(rows, used, area, pieces)
  height = rows.length
  width = rows[0].length

  # шукаємо першу вільну клітинку
  start_r = nil
  start_c = nil
  height.times do |r|
    width.times do |c|
      if start_r == nil && !used[r][c]
        start_r = r
        start_c = c
      end
    end
  end

  # вільних клітинок немає - пиріг розрізано
  if start_r == nil
    return true
  end

  w = width
  while w >= 1
    if area % w == 0
      h = area / w

      fits = (start_c + w <= width) && (start_r + h <= height)

      if fits && check_piece(rows, used, start_r, start_c, w, h)
        # позначаємо клітинки зайнятими
        h.times do |i|
          w.times do |j|
            used[start_r + i][start_c + j] = true
          end
        end

        # записуємо шматок як текст
        lines = []
        h.times do |i|
          lines << rows[start_r + i][start_c, w]
        end
        pieces << lines.join("\n")

        # пробуємо розрізати решту
        if find_pieces(rows, used, area, pieces)
          return true
        end

        # не вийшло - скасовуємо цей шматок
        pieces.pop
        h.times do |i|
          w.times do |j|
            used[start_r + i][start_c + j] = false
          end
        end
      end
    end
    w -= 1
  end

  false
end

# Головний метод: приймає пиріг (рядок), повертає масив шматків
def cut(cake_text)
  rows = cake_text.split("\n")
  height = rows.length
  width = rows[0].length

  # рахуємо родзинки
  raisins = 0
  rows.each do |row|
    row.each_char do |ch|
      if ch != "."
        raisins += 1
      end
    end
  end

  # якщо площа не ділиться порівну - розрізати неможливо
  if (width * height) % raisins != 0
    return []
  end
  area = width * height / raisins

  # used[r][c] - чи вже віддана клітинка якомусь шматку
  used = []
  height.times do
    used << Array.new(width, false)
  end

  pieces = []
  find_pieces(rows, used, area, pieces)
  pieces
end

# Перевірка

cake = "........\n" \
       "..o.....\n" \
       "...o....\n" \
       "........"

result = cut(cake)

if result.empty?
  puts "Розрізати пиріг неможливо"
else
  result.each_with_index do |piece, index|
    puts "Шматок #{index + 1}:"
    puts piece
    puts
  end
end