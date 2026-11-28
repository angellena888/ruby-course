# Головний файл гри "Морський бій"
require_relative "statistics"
require_relative "game"

def show_rules
  puts
  puts "Правила"
  puts "Поле 10x10: стовпці A-J, рядки 1-10."
  puts "У кожного гравця 10 кораблів: один на 4 клітинки, два на 3,"
  puts "три на 2 та чотири на 1. Кораблі не торкаються один одного."
  puts "Гравці стріляють по черзі. Введіть координати, наприклад B5."
  puts "Перемагає той, хто першим знищить усі кораблі суперника."
end

def show_menu
  puts
  puts "МОРСЬКИЙ БІЙ"
  puts "1 - Нова гра"
  puts "2 - Правила"
  puts "3 - Статистика"
  puts "0 - Вихід"
  print "Ваш вибір: "
end

stats = Statistics.new
running = true

while running
  show_menu
  input = gets

  if input == nil
    choice = "0"
  else
    choice = input.strip
  end

  if choice == "1"
    game = Game.new(stats)
    game.play
  elsif choice == "2"
    show_rules
  elsif choice == "3"
    stats.show
  elsif choice == "0"
    puts "До побачення!"
    stats.show
    running = false
  else
    puts "Помилка: оберіть пункт меню 1, 2, 3 або 0."
  end
end