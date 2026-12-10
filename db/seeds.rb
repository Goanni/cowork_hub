require "faker"

puts "ОЧИСТКА СТАРЫХ ДАННЫХ"
[Notification, BookingStatusHistory, Invoice, Booking, Rate, Workspace, Zone].each(&:delete_all)

puts "СОЗДАНИЕ СПРАВОЧНИКОВ"

member_role = Role.find_or_create_by!(name: "member") { |r| r.description = "Резидент коворкинга" }
admin_role  = Role.find_or_create_by!(name: "admin")  { |r| r.description = "Администратор коворкинга" }

ZoneType.find_or_create_by!(name: "Опенспейс")      { |z| z.description = "Открытое пространство" }
ZoneType.find_or_create_by!(name: "Тихая зона")     { |z| z.description = "Тихая зона" }
ZoneType.find_or_create_by!(name: "Переговорная")   { |z| z.description = "Переговорная комната" }
ZoneType.find_or_create_by!(name: "Конференц-зал")  { |z| z.description = "Конференц-зал" }

["Wi-Fi", "Розетки", "Настольные лампы", "Кондиционер", "Кулер с водой", "Микроволновка"].each do |name|
  Amenity.find_or_create_by!(name: name)
end

["Проектор", "Флипчарт", "Микрофон", "Колонки", "Принтер", "Веб-камера", "Монитор"].each do |name|
  Equipment.find_or_create_by!(name: name)
end

RateType.find_or_create_by!(name: "Час")     { |r| r.duration_hours = 1; r.duration_days = 0 }
RateType.find_or_create_by!(name: "День")    { |r| r.duration_hours = 0; r.duration_days = 1 }
RateType.find_or_create_by!(name: "Неделя")  { |r| r.duration_hours = 0; r.duration_days = 7 }
RateType.find_or_create_by!(name: "Месяц")   { |r| r.duration_hours = 0; r.duration_days = 30 }
RateType.find_or_create_by!(name: "Полгода") { |r| r.duration_hours = 0; r.duration_days = 180 }

puts "СОЗДАНИЕ ЗОН И РАБОЧИХ МЕСТ"

Zone.find_or_create_by!(name: "Опенспейс A") do |z|
  z.zone_type = ZoneType.find_by(name: "Опенспейс")
  z.description = "Открытая рабочая зона на 20 столов. Панорамные окна, регулируемые столы и кресла."
  z.capacity = 20
end

Zone.find_or_create_by!(name: "Тихая зона 1") do |z|
  z.zone_type = ZoneType.find_by(name: "Тихая зона")
  z.description = "Зона для работы в тишине. 10 столов с перегородками. Разговоры и звонки запрещены."
  z.capacity = 10
end

Zone.find_or_create_by!(name: "Переговорная 1") do |z|
  z.zone_type = ZoneType.find_by(name: "Переговорная")
  z.description = "Комната для встреч на 10 человек. Стол и кресла."
  z.capacity = 10
end

Zone.find_or_create_by!(name: "Конференц-зал A") do |z|
  z.zone_type = ZoneType.find_by(name: "Конференц-зал")
  z.description = "Зал для презентаций и конференций на 30 человек. Гибкая рассадка."
  z.capacity = 30
end

open_space = Zone.find_by(name: "Опенспейс A")
quiet_zone = Zone.find_by(name: "Тихая зона 1")
meeting_room_z = Zone.find_by(name: "Переговорная 1")
conf_hall_z = Zone.find_by(name: "Конференц-зал A")

(1..20).each do |i|
  Workspace.find_or_create_by!(zone: open_space, name: "Стол #{i}") do |w|
    w.type = "desk"
    w.capacity = 1
    w.description = "Стол в открытой зоне"
  end
end

(1..10).each do |i|
  Workspace.find_or_create_by!(zone: quiet_zone, name: "Стол #{i}") do |w|
    w.type = "desk"
    w.capacity = 1
    w.description = "Стол в тихой зоне"
  end
end

Workspace.find_or_create_by!(zone: meeting_room_z, name: "Переговорная 1") do |w|
  w.type = "meeting_room"
  w.capacity = 10
  w.description = "Комната для встреч"
end

Workspace.find_or_create_by!(zone: conf_hall_z, name: "Конференц-зал A") do |w|
  w.type = "conference_room"
  w.capacity = 30
  w.description = "Большой зал для мероприятий"
end

puts "СОЗДАНИЕ ЦЕН"

rate_types = RateType.all.index_by(&:name)

Workspace.all.each do |ws|
  base_price = case ws.zone.name
               when "Опенспейс A" then 150
               when "Тихая зона 1" then 200
               when "Переговорная 1" then 500
               when "Конференц-зал A" then 1500
               else 150
               end

  rate_types.each do |name, rt|
    price_multiplier = case name
                       when "Час" then 1
                       when "День" then 5
                       when "Неделя" then 28
                       when "Месяц" then 100
                       when "Полгода" then 500
                       end
    Rate.find_or_create_by!(workspace: ws, rate_type: rt) { |r| r.price = base_price * price_multiplier }
  end
end

puts "СОЗДАНИЕ ПОЛЬЗОВАТЕЛЕЙ"

User.find_or_create_by!(email: "admin@cowork.local") do |u|
  u.password = "admin12345"
  u.password_confirmation = "admin12345"
  u.first_name = "Анна"
  u.last_name = "Гончарова"
  u.phone = "+79000000000"
  u.role = admin_role
end

User.find_or_create_by!(email: "member@cowork.local") do |u|
  u.password = "member12345"
  u.password_confirmation = "member12345"
  u.first_name = "Иван"
  u.last_name = "Иванов"
  u.phone = "+79000000001"
  u.role = member_role
end

existing_members = User.where(role: member_role).count
members_to_create = [100 - existing_members, 0].max

members_to_create.times do |i|
  User.create!(
    email: "member#{existing_members + i + 1}@cowork.local",
    password: "password123",
    password_confirmation: "password123",
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    phone: Faker::PhoneNumber.cell_phone,
    role: member_role
  )
end

puts "ГЕНЕРАЦИЯ ОПЕРАТИВНЫХ ДАННЫХ"


if Booking.count < 1000
  members = User.where(role: member_role).to_a
  workspaces = Workspace.all.to_a
  all_rate_types = RateType.all.to_a
  statuses = %w[pending confirmed cancelled completed]

  members.each do |user|
    20.times do
      workspace = workspaces.sample
      
      days_in_future = rand(1..180)
      start_time = (Time.current + days_in_future.days).beginning_of_hour + rand(7..20).hours
      
      rate_type = all_rate_types.sample
      end_time = start_time + rate_type.duration_hours.hours + rate_type.duration_days.days

      next if end_time.hour > Workspace::WORK_END_HOUR

      if workspace.bookings.where(status: %w[pending confirmed])
                    .where("start_time < ? AND end_time > ?", end_time, start_time)
                    .exists?
        next
      end

      rate = Rate.find_by(workspace: workspace, rate_type: rate_type)
      next if rate.nil?

      status = statuses.sample

      begin
        booking = Booking.create!(
          user: user,
          workspace: workspace,
          start_time: start_time,
          end_time: end_time,
          total_price: rate.price,
          status: status
        )

        BookingStatusHistory.create!(booking: booking, status: "pending", changed_at: booking.created_at)
        if status != "pending"
          BookingStatusHistory.create!(booking: booking, status: status, changed_at: booking.created_at + rand(1..24).hours)
        end

        if %w[confirmed completed].include?(status)
          invoice_status = status == "completed" ? "paid" : "pending"
          Invoice.create!(
            booking: booking,
            user: user,
            amount: rate.price,
            status: invoice_status,
            issued_at: booking.created_at,
            paid_at: invoice_status == "paid" ? booking.created_at + rand(1..48).hours : nil
          )
        end

        Notification.create!(
          user: user,
          booking: booking,
          message: "Бронь на #{workspace.name} создана",
          read: [true, false].sample
        )
      rescue ActiveRecord::RecordInvalid
        next
      end
    end
  end
else
  puts "  Оперативные данные уже есть (#{Booking.count} броней) — пропускаем генерацию."
end


puts "ГОТОВО"
puts "  Bookings: #{Booking.count}"
puts "  Invoices: #{Invoice.count}"
puts "  BookingStatusHistory: #{BookingStatusHistory.count}"
puts "  Notifications: #{Notification.count}"