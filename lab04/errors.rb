# Загальна помилка гри
class GameError < StandardError
end

# Помилка: неправильні координати
class InvalidCoordinateError < GameError
end

# Помилка: повторний постріл в ту саму клітинку
class AlreadyShotError < GameError
end