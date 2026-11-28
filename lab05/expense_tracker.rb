require "json"
require_relative "expense"

# Клас зберігає список витрат, читає і записує файл
class ExpenseTracker
  attr_reader :expenses

  def initialize(file_name)
    @file_name = file_name
    @expenses = []
  end

  # Робота з файлом

  # Читає JSON-файл і повертає список записів (масив).
  # Якщо щось не так - викликає ExpenseError.
  def read_json_array(path)
    begin
      text = File.read(path, encoding: "UTF-8")
    rescue SystemCallError => e
      raise ExpenseError, "не вдалося прочитати файл #{path} (#{e.message})"
    end

    if !text.valid_encoding?
      raise ExpenseError, "файл #{path} має бути збережений у кодуванні UTF-8"
    end

    text = text.sub("\uFEFF", "")   # прибираємо BOM, який додає Блокнот

    if text.strip.empty?
      raise ExpenseError, "файл #{path} порожній"
    end

    begin
      data = JSON.parse(text)
    rescue JSON::ParserError
      raise ExpenseError, "файл #{path} пошкоджений (некоректний JSON)"
    end

    if !data.is_a?(Array)
      raise ExpenseError, "у файлі #{path} має бути список записів у квадратних дужках [...]"
    end

    data
  end

  # Завантажує витрати при старті програми.
  # Якщо файлу немає - порожній список. Якщо є проблеми - ExpenseError.
  def load
    if !File.exist?(@file_name)
      @expenses = []
      return
    end

    data = read_json_array(@file_name)
    loaded = []
    used_ids = []

    data.each_with_index do |item, index|
      begin
        if !item.is_a?(Hash)
          raise ExpenseError, "запис має бути об'єктом JSON"
        end

        id = Expense.check_id(item["id"])
        if used_ids.include?(id)
          raise ExpenseError, "id #{id} повторюється"
        end

        loaded << Expense.from_hash(item, id)
        used_ids << id
      rescue ExpenseError => e
        raise ExpenseError, "запис №#{index + 1} у файлі #{@file_name}: #{e.message}"
      end
    end

    @expenses = loaded
  end

  # Зберігає витрати у файл. Спочатку пишемо у тимчасовий файл,
  # потім перейменовуємо - так старий файл не зіпсується при помилці.
  def save
    data = []
    @expenses.each do |expense|
      data << expense.to_data
    end

    temp_name = @file_name + ".tmp"
    begin
      File.write(temp_name, JSON.pretty_generate(data), encoding: "UTF-8")
      File.rename(temp_name, @file_name)
    rescue StandardError => e
      raise ExpenseError, "не вдалося зберегти файл (#{e.message})"
    end
  end

  # Намагається зберегти. Якщо не вийшло - повертає старий список (backup)
  def save_or_rollback(backup)
    begin
      save
    rescue ExpenseError => e
      @expenses = backup
      raise ExpenseError, "#{e.message}. Зміни скасовано, список витрат не змінився."
    end
  end

  # Дії зі списком

  def next_id
    max_id = 0
    @expenses.each do |expense|
      if expense.id > max_id
        max_id = expense.id
      end
    end
    max_id + 1
  end

  def find(id)
    @expenses.each do |expense|
      if expense.id == id
        return expense
      end
    end
    nil
  end

  # Додає нову витрату (id генерується автоматично)
  def add(date, amount, category, description)
    expense = Expense.new(
      next_id,
      Expense.check_date(date),
      Expense.check_amount(amount),
      Expense.check_category(category),
      Expense.check_description(description)
    )

    backup = @expenses
    @expenses = backup + [expense]
    save_or_rollback(backup)
    expense
  end

  def delete(expense)
    backup = @expenses
    @expenses = backup - [expense]
    save_or_rollback(backup)
  end

  # Імпортує витрати з JSON-файла. Усе або нічого:
  # якщо хоч один запис неправильний - не додається жоден.
  # Нові id призначаються автоматично, тому конфліктів не буде.
  def import_file(path)
    data = read_json_array(path)
    if data.empty?
      return 0
    end

    new_expenses = []
    current_id = next_id

    data.each_with_index do |item, index|
      begin
        if !item.is_a?(Hash)
          raise ExpenseError, "запис має бути об'єктом JSON"
        end

        # якщо в файлі є поле id, воно теж має бути коректним (але ми його не використовуємо)
        if item.key?("id")
          Expense.check_id(item["id"])
        end

        new_expenses << Expense.from_hash(item, current_id)
        current_id += 1
      rescue ExpenseError => e
        raise ExpenseError, "запис №#{index + 1} у файлі імпорту: #{e.message}. Імпорт скасовано, нічого не додано."
      end
    end

    backup = @expenses
    @expenses = backup + new_expenses
    save_or_rollback(backup)
    new_expenses.length
  end

  # Вибірки та статистика

  # Сортування: за датою, а для однакових дат - за id
  def sorted(list)
    list.sort_by { |expense| [expense.date, expense.id] }
  end

  # Фільтр. Якщо параметр nil - цей фільтр не застосовується.
  # Період включає обидві дати.
  def filter(category, start_date, end_date)
    if start_date != nil && end_date != nil && start_date > end_date
      raise ExpenseError, "початкова дата не може бути пізнішою за кінцеву"
    end

    result = []
    @expenses.each do |expense|
      next if category != nil && expense.category != category
      next if start_date != nil && expense.date < start_date
      next if end_date != nil && expense.date > end_date
      result << expense
    end
    result
  end

  # Сума (в копійках) для списку витрат
  def total_of(list)
    sum = 0
    list.each do |expense|
      sum += expense.amount_in_kopecks
    end
    sum
  end

  # Сума по кожній категорії (повертає словник)
  def sum_by_category
    result = {}
    Expense::CATEGORIES.each do |category|
      result[category] = total_of(filter(category, nil, nil))
    end
    result
  end

  # Усі найбільші витрати (їх може бути кілька)
  def largest
    max_amount = 0
    @expenses.each do |expense|
      if expense.amount_in_kopecks > max_amount
        max_amount = expense.amount_in_kopecks
      end
    end

    result = []
    @expenses.each do |expense|
      if expense.amount_in_kopecks == max_amount
        result << expense
      end
    end
    result
  end
end
