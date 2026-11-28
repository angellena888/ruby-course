require_relative "board"
require_relative "computer_player"
require_relative "coordinates"
require_relative "errors"

class Game
  def initialize(stats)
    @stats = stats
  end

  # Запускає одну партію
  def play
    @player_board = Board.new
    @computer_board = Board.new
    @player_board.place_ships_randomly
    @computer_board.place_ships_randomly
    @computer = ComputerPlayer.new

    puts
    puts "Гра почалася! Кораблі розставлено автоматично."

    while true
      show_boards

      # хід гравця
      result = player_turn
      if result == :quit
        puts "Гру перервано."
        return
      end

      if @computer_board.all_sunk?
        show_boards
        puts "Вітаємо! Ви знищили всі кораблі комп'ютера. Ви перемогли!"
        @stats.add_win
        return
      end

      # хід комп'ютера
      computer_turn

      if @player_board.all_sunk?
        show_boards
        puts "Комп'ютер знищив усі ваші кораблі. Ви програли."
        @stats.add_loss
        return
      end
    end
  end

  # Виводить два поля поруч
  def show_boards
    left = @player_board.to_lines(true)
    right = @computer_board.to_lines(false)

    puts
    puts "Ваше поле".ljust(26) + "Поле комп'ютера"
    left.length.times do |i|
      puts left[i].ljust(26) + right[i]
    end
    puts "S - корабель, X - влучання, o - промах, . - невідомо"
  end

  # Текст результату пострілу
  def result_text(result)
    if result == :miss
      "Промах."
    elsif result == :hit
      "Влучання!"
    else
      "Корабель знищено!"
    end
  end

  # Хід гравця. Повторює запит, поки не буде правильного пострілу
  def player_turn
    while true
      print "Ваш постріл (наприклад B5, q - вихід): "
      input = gets

      if input == nil || input.strip.downcase == "q"
        return :quit
      end

      begin
        row, col = Coordinates.parse(input)
        result = @computer_board.shoot(row, col)
        puts "Ви стріляєте в #{Coordinates.to_text(row, col)}: #{result_text(result)}"
        return result
      rescue GameError => e
        puts "Помилка: #{e.message}"
      end
    end
  end

  # Хід комп'ютера
  def computer_turn
    row, col = @computer.next_shot
    result = @player_board.shoot(row, col)
    puts "Комп'ютер стріляє в #{Coordinates.to_text(row, col)}: #{result_text(result)}"
  end
end