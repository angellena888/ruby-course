# ExpenseTracker - облік витрат. Запуск: ruby main.rb
require_relative "expense_tracker"

# Щоб українські літери читались правильно
Encoding.default_external = Encoding::UTF_8
$stdin.set_encoding(Encoding::UTF_8)

DATA_FILE = File.join(__dir__, "expenses.json")

# ---------- Допоміжні методи ----------

# Запитує рядок у користувача
def ask(prompt)
  print prompt
  line = gets

  if line == nil
    puts
    puts "Введення завершено. Програму закрито (усі зміни вже збережено)."
    exit
  end

  if !line.valid_encoding?
    raise ExpenseError, "некоректні символи у введенні (потрібне кодування UTF-8)"
  end

  line.strip
end

# Перетворює текст у додатне ціле число
def parse_positive_integer(text, name)
  if text.to_i.to_s != text || text.to_i <= 0
    raise ExpenseError, "#{name} має бути додатним цілим числом"
  end
  text.to_i
end

# Запитує дату. Порожній ввід означає "без обмеження" (nil)
def ask_optional_date(prompt)
  text = ask(prompt)
  if text == ""
    return nil
  end
  Expense.check_date(text)
end

# Виводить таблицю витрат
def show_table(expenses)
  puts "ID".ljust(5) + "Дата".ljust(12) + "Категорія".ljust(15) + "Сума, грн".rjust(14) + "  Опис"
  puts "-" * 70
  expenses.each do |expense|
    description = expense.description.gsub(/\s/, " ")
    puts expense.id.to_s.ljust(5) + expense.date.ljust(12) + expense.category.ljust(15) +
         expense.amount_text.rjust(14) + "  " + description
  end
end

# ---------- Дії меню ----------

def add_expense(tracker)
  date = Expense.check_date(ask("Дата (YYYY-MM-DD): "))
  amount = Expense.check_amount(parse_positive_integer(ask("Сума в копійках (наприклад, 12550): "), "Сума"))
  category = Expense.check_category(ask("Категорія (food, transport, study, entertainment, other): ").downcase)
  description = Expense.check_description(ask("Опис (до 200 символів): "))

  expense = tracker.add(date, amount, category, description)
  puts "Витрату додано (id #{expense.id})."
end

def show_all(tracker)
  if tracker.expenses.empty?
    puts "Витрат ще немає."
    return
  end

  show_table(tracker.sorted(tracker.expenses))
  puts "Усього записів: #{tracker.expenses.length}"
end

def filter_expenses(tracker)
  category = nil
  category_text = ask("Категорія (Enter - усі): ").downcase
  if category_text != ""
    category = Expense.check_category(category_text)
  end

  start_date = ask_optional_date("Початкова дата YYYY-MM-DD (Enter - без обмеження): ")
  end_date = ask_optional_date("Кінцева дата YYYY-MM-DD (Enter - без обмеження): ")

  result = tracker.filter(category, start_date, end_date)

  if result.empty?
    puts "За цими умовами витрат не знайдено."
  else
    show_table(tracker.sorted(result))
  end
  puts "Сума: #{Expense.money_text(tracker.total_of(result))} грн"
end

def delete_expense(tracker)
  id = parse_positive_integer(ask("id витрати для видалення: "), "id")

  expense = tracker.find(id)
  if expense == nil
    raise ExpenseError, "витрату з id #{id} не знайдено"
  end

  show_table([expense])
  answer = ask("Видалити цей запис? (y - так, n - ні): ").downcase

  if answer == "y"
    tracker.delete(expense)
    puts "Витрату видалено."
  elsif answer == "n"
    puts "Видалення скасовано."
  else
    puts "Невідома відповідь. Видалення скасовано."
  end
end

def import_expenses(tracker)
  path = ask("Шлях до JSON-файла: ").delete('"')
  if path == ""
    raise ExpenseError, "шлях до файла не введено"
  end

  count = tracker.import_file(path)
  if count == 0
    puts "Файл не містить записів. Нічого не імпортовано."
  else
    puts "Імпортовано витрат: #{count}."
  end
end

def show_general_statistics(tracker)
  if tracker.expenses.empty?
    puts "Витрат ще немає. Загальна сума: 0.00 грн"
    return
  end

  puts "Загальна сума: #{Expense.money_text(tracker.total_of(tracker.expenses))} грн"

  puts
  puts "Суми за категоріями:"
  tracker.sum_by_category.each do |category, sum|
    puts "  " + category.ljust(15) + Expense.money_text(sum).rjust(12) + " грн"
  end

  puts
  puts "Найбільша витрата (якщо їх кілька - усі):"
  show_table(tracker.sorted(tracker.largest))
end

def show_period_sum(tracker)
  start_date = Expense.check_date(ask("Початкова дата (YYYY-MM-DD): "))
  end_date = Expense.check_date(ask("Кінцева дата (YYYY-MM-DD): "))

  result = tracker.filter(nil, start_date, end_date)

  if result.empty?
    puts "За цей період витрат не знайдено."
  else
    show_table(tracker.sorted(result))
  end
  puts "Сума за період: #{Expense.money_text(tracker.total_of(result))} грн"
end

def statistics_menu(tracker)
  while true
    puts
    puts "--- Статистика ---"
    puts "1 - Загальна статистика"
    puts "2 - Сума за період"
    puts "0 - Назад"

    begin
      choice = ask("Ваш вибір: ")

      if choice == "1"
        show_general_statistics(tracker)
      elsif choice == "2"
        show_period_sum(tracker)
      elsif choice == "0"
        return
      else
        puts "Помилка: невідома команда. Оберіть 1, 2 або 0."
      end
    rescue ExpenseError => e
      puts "Помилка: #{e.message}"
    end
  end
end

def show_main_menu
  puts
  puts "=== ExpenseTracker ==="
  puts "1 - Додати витрату"
  puts "2 - Переглянути всі витрати"
  puts "3 - Фільтрація за категорією та періодом"
  puts "4 - Видалити витрату"
  puts "5 - Статистика"
  puts "6 - Імпорт з JSON-файла"
  puts "0 - Вихід"
end

# ---------- Головна програма ----------

tracker = ExpenseTracker.new(DATA_FILE)

begin
  tracker.load
rescue ExpenseError => e
  puts "Помилка завантаження даних: #{e.message}"
  puts "Програму зупинено. Файл з даними не було змінено."
  exit 1
end

running = true
while running
  show_main_menu

  begin
    choice = ask("Ваш вибір: ")

    if choice == "1"
      add_expense(tracker)
    elsif choice == "2"
      show_all(tracker)
    elsif choice == "3"
      filter_expenses(tracker)
    elsif choice == "4"
      delete_expense(tracker)
    elsif choice == "5"
      statistics_menu(tracker)
    elsif choice == "6"
      import_expenses(tracker)
    elsif choice == "0"
      puts "До побачення! Усі зміни вже збережено."
      running = false
    else
      puts "Помилка: невідома команда. Оберіть число від 0 до 6."
    end
  rescue ExpenseError => e
    puts "Помилка: #{e.message}"
  end
end
