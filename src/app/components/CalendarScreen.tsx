import { useState, useMemo } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { useCaffeine } from '../context/CaffeineContext';

export function CalendarScreen() {
  const { getTotalForDate, getIntakesForDate, settings } = useCaffeine();
  const [currentDate, setCurrentDate] = useState(new Date());
  const [selectedDate, setSelectedDate] = useState<Date | null>(null);

  const monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  const daysOfWeek = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  const getDaysInMonth = (date: Date) => {
    const year = date.getFullYear();
    const month = date.getMonth();
    const firstDay = new Date(year, month, 1);
    const lastDay = new Date(year, month + 1, 0);
    const daysInMonth = lastDay.getDate();
    const startingDayOfWeek = firstDay.getDay();

    return { daysInMonth, startingDayOfWeek, year, month };
  };

  const { daysInMonth, startingDayOfWeek, year, month } = getDaysInMonth(currentDate);

  const getCellColor = (date: Date) => {
    const total = getTotalForDate(date);
    const threshold = settings.dailyThreshold;
    const percentage = (total / threshold) * 100;

    if (total === 0) return 'rgba(245, 240, 235, 0.05)';
    if (percentage >= 100) return 'rgba(232, 83, 56, 0.3)';
    if (percentage >= 80) return 'rgba(255, 167, 38, 0.3)';
    return 'rgba(76, 175, 80, 0.3)';
  };

  const previousMonth = () => {
    setCurrentDate(new Date(year, month - 1, 1));
    setSelectedDate(null);
  };

  const nextMonth = () => {
    setCurrentDate(new Date(year, month + 1, 1));
    setSelectedDate(null);
  };

  const formatTime = (timestamp: number) => {
    const date = new Date(timestamp);
    const hours = date.getHours();
    const minutes = date.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    const hour12 = hours % 12 || 12;
    return `${hour12}:${minutes.toString().padStart(2, '0')} ${ampm}`;
  };

  // Calculate weekly average for current week
  const weeklyAverage = useMemo(() => {
    const now = new Date();
    const dayOfWeek = now.getDay();
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - dayOfWeek);
    weekStart.setHours(0, 0, 0, 0);

    let total = 0;
    let count = 0;

    for (let i = 0; i <= dayOfWeek; i++) {
      const date = new Date(weekStart);
      date.setDate(weekStart.getDate() + i);
      const dayTotal = getTotalForDate(date);
      total += dayTotal;
      count++;
    }

    return count > 0 ? Math.round(total / count) : 0;
  }, [getTotalForDate]);

  // Count late intakes this week (after 2 PM)
  const lateIntakesThisWeek = useMemo(() => {
    const now = new Date();
    const dayOfWeek = now.getDay();
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - dayOfWeek);
    weekStart.setHours(0, 0, 0, 0);

    let lateCount = 0;

    for (let i = 0; i <= dayOfWeek; i++) {
      const date = new Date(weekStart);
      date.setDate(weekStart.getDate() + i);
      const intakes = getIntakesForDate(date);
      
      intakes.forEach(intake => {
        const intakeDate = new Date(intake.timestamp);
        if (intakeDate.getHours() >= 14) {
          lateCount++;
        }
      });
    }

    return lateCount;
  }, [getIntakesForDate]);

  const renderCalendarDays = () => {
    const days = [];

    // Empty cells for days before month starts
    for (let i = 0; i < startingDayOfWeek; i++) {
      days.push(
        <div key={`empty-${i}`} className="aspect-square" />
      );
    }

    // Actual days
    for (let day = 1; day <= daysInMonth; day++) {
      const date = new Date(year, month, day);
      const isToday = 
        date.toDateString() === new Date().toDateString();
      const isSelected = 
        selectedDate?.toDateString() === date.toDateString();
      const total = getTotalForDate(date);

      days.push(
        <button
          key={day}
          onClick={() => setSelectedDate(date)}
          className="aspect-square rounded-xl flex flex-col items-center justify-center relative transition-all active:scale-95"
          style={{
            backgroundColor: isSelected 
              ? 'var(--amber)' 
              : getCellColor(date),
            border: isToday 
              ? '2px solid var(--amber)' 
              : '1px solid rgba(245, 240, 235, 0.1)',
          }}
        >
          <div 
            className="text-sm"
            style={{ 
              fontWeight: isToday ? 600 : 500,
              color: isSelected ? 'var(--espresso-dark)' : 'var(--off-white)',
            }}
          >
            {day}
          </div>
          {total > 0 && (
            <div 
              className="text-xs mt-0.5"
              style={{ 
                color: isSelected ? 'var(--espresso-dark)' : 'rgba(245, 240, 235, 0.6)',
                fontSize: '10px',
              }}
            >
              {total}mg
            </div>
          )}
        </button>
      );
    }

    return days;
  };

  const selectedIntakes = selectedDate ? getIntakesForDate(selectedDate) : [];
  const selectedTotal = selectedDate ? getTotalForDate(selectedDate) : 0;

  return (
    <div className="flex flex-col h-full pb-20">
      {/* Header with Month Navigation */}
      <div 
        className="px-5 py-4 border-b"
        style={{ borderColor: 'rgba(245, 240, 235, 0.1)' }}
      >
        <div className="flex items-center justify-between mb-4">
          <button
            onClick={previousMonth}
            className="w-9 h-9 rounded-full flex items-center justify-center"
            style={{ backgroundColor: 'rgba(245, 240, 235, 0.1)' }}
          >
            <ChevronLeft className="w-5 h-5" />
          </button>
          
          <h2 className="text-xl" style={{ fontWeight: 600 }}>
            {monthNames[month]} {year}
          </h2>

          <button
            onClick={nextMonth}
            className="w-9 h-9 rounded-full flex items-center justify-center"
            style={{ backgroundColor: 'rgba(245, 240, 235, 0.1)' }}
          >
            <ChevronRight className="w-5 h-5" />
          </button>
        </div>

        {/* Weekly Average */}
        <div 
          className="rounded-xl p-3"
          style={{
            backgroundColor: 'rgba(232, 168, 56, 0.1)',
            border: '1px solid rgba(232, 168, 56, 0.2)',
          }}
        >
          <div className="flex items-center justify-between">
            <div>
              <div className="text-xs opacity-60 mb-0.5">Weekly Average</div>
              <div className="text-lg" style={{ fontWeight: 600, color: 'var(--amber)' }}>
                {weeklyAverage}mg/day
              </div>
            </div>
            <div className="text-right">
              <div className="text-xs opacity-60">This Week</div>
            </div>
          </div>
        </div>
      </div>

      {/* Calendar Grid */}
      <div className="flex-1 overflow-y-auto px-5 py-4">
        {/* Day Labels */}
        <div className="grid grid-cols-7 gap-2 mb-2">
          {daysOfWeek.map((day) => (
            <div
              key={day}
              className="text-center text-xs opacity-60 py-1"
              style={{ fontWeight: 500 }}
            >
              {day}
            </div>
          ))}
        </div>

        {/* Calendar Days */}
        <div className="grid grid-cols-7 gap-2 mb-4">
          {renderCalendarDays()}
        </div>

        {/* Sleep Health Insight */}
        {lateIntakesThisWeek > 0 && (
          <div 
            className="rounded-xl p-4 mb-4"
            style={{
              backgroundColor: 'rgba(232, 168, 56, 0.1)',
              border: '1px solid rgba(232, 168, 56, 0.2)',
            }}
          >
            <div className="text-xs mb-1" style={{ color: 'var(--amber)', fontWeight: 500 }}>
              ⚠️ Sleep Health Alert
            </div>
            <div className="text-sm opacity-80">
              {lateIntakesThisWeek} late intake{lateIntakesThisWeek !== 1 ? 's' : ''} this week may affect sleep
            </div>
          </div>
        )}

        {/* Selected Date Details */}
        {selectedDate && selectedIntakes.length > 0 && (
          <div 
            className="rounded-2xl overflow-hidden"
            style={{
              backgroundColor: 'rgba(245, 240, 235, 0.05)',
              border: '1px solid rgba(245, 240, 235, 0.1)',
            }}
          >
            <div 
              className="px-4 py-3 border-b"
              style={{ 
                backgroundColor: 'rgba(232, 168, 56, 0.1)',
                borderColor: 'rgba(245, 240, 235, 0.1)',
              }}
            >
              <div className="text-sm opacity-60">
                {selectedDate.toLocaleDateString('en-US', { 
                  weekday: 'long', 
                  month: 'long', 
                  day: 'numeric' 
                })}
              </div>
              <div className="text-lg mt-1" style={{ fontWeight: 600, color: 'var(--amber)' }}>
                {selectedTotal}mg total
              </div>
            </div>
            
            <div className="p-4 space-y-3">
              {selectedIntakes.map((intake) => (
                <div
                  key={intake.id}
                  className="flex items-center justify-between"
                >
                  <div className="flex items-center gap-3">
                    <div 
                      className="w-10 h-10 rounded-xl flex items-center justify-center text-lg"
                      style={{ backgroundColor: 'rgba(245, 240, 235, 0.1)' }}
                    >
                      {intake.category === 'coffee' ? '☕' : intake.category === 'beverage' ? '🍵' : '🥤'}
                    </div>
                    <div>
                      <div className="text-sm" style={{ fontWeight: 500 }}>
                        {intake.drinkName}
                      </div>
                      <div className="text-xs opacity-60">
                        {intake.quantity}x • {intake.caffeineMg * intake.quantity}mg
                      </div>
                    </div>
                  </div>
                  <div className="text-xs opacity-60">
                    {formatTime(intake.timestamp)}
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {selectedDate && selectedIntakes.length === 0 && (
          <div 
            className="rounded-2xl p-6 text-center"
            style={{
              backgroundColor: 'rgba(245, 240, 235, 0.05)',
              border: '1px solid rgba(245, 240, 235, 0.1)',
            }}
          >
            <div className="text-4xl mb-2">📅</div>
            <div className="text-sm opacity-60">No caffeine logged on this day</div>
          </div>
        )}
      </div>
    </div>
  );
}