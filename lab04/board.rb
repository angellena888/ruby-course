require_relative "ship"
require_relative "errors"
require_relative "coordinates"

# "Ігрове поле" 10x10
class Board
  # 1 корабель на 4, 2 на 3, 3 на 2, 4 на 1
  SHIP_SIZES = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1]

  def initialize
    @size = Coordinates::SIZE
    @ships = []
    @shots = []   # @shots[r][c] = true, якщо в клітинку вже стріляли
    @size.times do
      @shots << Array.new(@size, false)
    end
  end

  # Повертає корабель, який стоїть у клітинці (або nil)
  def ship_at(row, col)
    @ships.each do |ship|
      if ship.has_cell?(row, col)
        return ship
      end
    end
    nil
  end

  # Чи клітинка всередині поля?
  def inside?(row, col)
    row >= 0 && row < @size && col >= 0 && col < @size
  end

  # Чи можна поставити корабель? Поруч (навіть по діагоналі) не має бути інших кораблів
  def can_place?(cells)
    cells.each do |cell|
      (-1..1).each do |dr|
        (-1..1).each do |dc|
          r = cell[0] + dr
          c = cell[1] + dc
          if inside?(r, c) && ship_at(r, c) != nil
            return false
          end
        end
      end
    end
    true
  end

  # Автоматично розставляє всі кораблі
  def place_ships_randomly
    SHIP_SIZES.each do |length|
      placed = false

      while !placed
        row = rand(@size)
        col = rand(@size)
        horizontal = rand(2) == 0

        # складаємо список клітинок майбутнього корабля
        cells = []
        length.times do |i|
          if horizontal
            cells << [row, col + i]
          else
            cells << [row + i, col]
          end
        end

        # перевіряємо останню клітинку (щоб корабель не вийшов за поле)
        last = cells.last
        if inside?(last[0], last[1]) && can_place?(cells)
          @ships << Ship.new(cells)
          placed = true
        end
      end
    end
  end

  # Постріл. Повертає :miss, :hit або :sunk
  def shoot(row, col)
    if @shots[row][col]
      raise AlreadyShotError, "ви вже стріляли в цю клітинку"
    end

    @shots[row][col] = true

    ship = ship_at(row, col)
    if ship == nil
      return :miss
    end

    ship.hit(row, col)
    if ship.sunk?
      return :sunk
    end

    :hit
  end

  # Чи знищені всі кораблі?
  def all_sunk?
    @ships.each do |ship|
      if !ship.sunk?
        return false
      end
    end
    true
  end

  # Символ для клітинки: o - промах, X - влучання, S - корабель, . - невідомо
  def cell_symbol(row, col, show_ships)
    ship = ship_at(row, col)

    if @shots[row][col]
      if ship == nil
        return "o"
      else
        return "X"
      end
    end

    if ship != nil && show_ships
      return "S"
    end

    "."
  end

  # Повертає поле як список рядків (для виведення в консоль)
  def to_lines(show_ships)
    lines = []
    lines << "   A B C D E F G H I J"
    @size.times do |r|
      line = (r + 1).to_s.rjust(2) + " "
      @size.times do |c|
        line += cell_symbol(r, c, show_ships) + " "
      end
      lines << line
    end
    lines
  end
end