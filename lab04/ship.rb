class Ship
  attr_reader :cells

  # cells - список клітинок корабля, наприклад [[0, 0], [0, 1]]
  def initialize(cells)
    @cells = cells
    @hits = []   # клітинки, у які влучили
  end

  # Чи займає корабель цю клітинку?
  def has_cell?(row, col)
    @cells.include?([row, col])
  end

  # Запам'ятовуємо влучання
  def hit(row, col)
    if !@hits.include?([row, col])
      @hits << [row, col]
    end
  end

  # Корабель знищено, якщо влучили в усі його клітинки
  def sunk?
    @hits.length == @cells.length
  end
end