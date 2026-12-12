Zone.find_each do |z|
  base = case z.name
         when "Опенспейс A" then 150
         when "Тихая зона 1" then 200
         when "Переговорная 1" then 500
         when "Конференц-зал A" then 1500
         else 150
         end

  z.workspaces.each do |w|
    w.rates.each do |r|
      m = case r.rate_type.name
          when "Час" then 1
          when "День" then 5
          when "Неделя" then 28
          when "Месяц" then 100
          when "Полгода" then 500
          else 1
          end
      r.update(price: base * m)
    end
  end
end
puts "Цены обновлены"