# Гра "Судоку" 4x4
# 0 - це порожня клітинка

# Початкове поле
def start_board
  [
    [1, 0, 0, 4],
    [0, 4, 1, 0],
    [2, 0, 0, 3],
    [0, 3, 2, 0]
  ]
end

# Виводить поле в консоль
def print_board(board)
  puts
  puts "    1 2   3 4"
  puts "  +-----+-----+"
  4.times do |r|
    line = "#{r + 1} | "
    4.times do |c|
      if board[r][c] == 0
        line += ". "
      else
        line += "#{board[r][c]} "
      end
      if c == 1
        line += "| "
      end
    end
    line += "|"
    puts line
    if r == 1
      puts "  +-----+-----+"
    end
  end
  puts "  +-----+-----+"
end

# Чи є число в рядку?
def row_has_number?(board, row, num)
  board[row].include?(num)
end

# Чи є число в стовпці?
def col_has_number?(board, col, num)
  4.times do |r|
    if board[r][col] == num
      return true
    end
  end
  false
end

# Чи є число в блоці 2x2?
def block_has_number?(board, row, col, num)
  start_row = row / 2 * 2   # перший рядок блоку (0 або 2)
  start_col = col / 2 * 2   # перший стовпець блоку (0 або 2)

  2.times do |i|
    2.times do |j|
      if board[start_row + i][start_col + j] == num
        return true
      end
    end
  end
  false
end

# Чи заповнене все поле? (немає нулів)
def board_full?(board)
  board.each do |row|
    if row.include?(0)
      return false
    end
  end
  true
end

# Запитує введення, поки користувач не введе правильне значення.
# Якщо введено "q" - вихід з гри.
def ask(text, allowed)
  while true
    print text
    input = gets
    if input == nil
      return "q"
    end
    input = input.chomp.strip.downcase

    if input == "q" || allowed.include?(input)
      return input
    end
    puts "Помилка: введіть одне з: #{allowed.join(', ')} (або q для виходу)"
  end
end

# Основна гра
def play_game
  board = start_board

  # fixed[r][c] = true, якщо це початкове число (його змінювати не можна)
  fixed = []
  4.times do |r|
    fixed_row = []
    4.times do |c|
      fixed_row << (board[r][c] != 0)
    end
    fixed << fixed_row
  end

  moves = 0    # кількість правильних ходів
  errors = 0   # кількість помилок

  puts "Гра Судоку 4x4"
  puts "У кожному рядку, стовпці та блоці 2x2 числа від 1 до 4 не повторюються."
  puts "Щоб очистити клітинку, введіть число 0. Для виходу введіть q."

  while true
    print_board(board)

    # вводимо рядок, стовпець і число
    row_text = ask("Рядок (1-4): ", ["1", "2", "3", "4"])
    if row_text == "q"
      puts "Гру завершено достроково."
      break
    end

    col_text = ask("Стовпець (1-4): ", ["1", "2", "3", "4"])
    if col_text == "q"
      puts "Гру завершено достроково."
      break
    end

    num_text = ask("Число (1-4, 0 - очистити): ", ["0", "1", "2", "3", "4"])
    if num_text == "q"
      puts "Гру завершено достроково."
      break
    end

    # перетворюємо в числа
    row = row_text.to_i - 1
    col = col_text.to_i - 1
    num = num_text.to_i

    if fixed[row][col]
      puts "Помилка: це початкове число, його змінювати не можна!"
      errors += 1
    else
      old = board[row][col]
      board[row][col] = 0   # тимчасово очищаємо клітинку для перевірки

      if num == 0
        puts "Клітинку очищено."
        moves += 1
      elsif row_has_number?(board, row, num)
        puts "Помилка: у цьому рядку вже є число #{num}!"
        board[row][col] = old
        errors += 1
      elsif col_has_number?(board, col, num)
        puts "Помилка: у цьому стовпці вже є число #{num}!"
        board[row][col] = old
        errors += 1
      elsif block_has_number?(board, row, col, num)
        puts "Помилка: у цьому блоці 2x2 вже є число #{num}!"
        board[row][col] = old
        errors += 1
      else
        board[row][col] = num
        puts "Хід прийнято."
        moves += 1
      end
    end

    # перевірка перемоги після кожного ходу
    if board_full?(board)
      print_board(board)
      puts "Вітаємо! Ви правильно заповнили все поле. Перемога!"
      break
    end
  end

  puts
  puts "Статистика: ходів - #{moves}, помилок - #{errors}"
end

play_game