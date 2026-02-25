import { Coffee, Plus } from 'lucide-react';
import { BEVERAGE_TEMPLATES } from '../types/caffeine';
import { useCaffeine } from '../context/CaffeineContext';

interface HomeScreenProps {
  onAddIntake: () => void;
}

export function HomeScreen({ onAddIntake }: HomeScreenProps) {
  const { getTodayTotal, settings, addIntake, getLastIntake } = useCaffeine();
  const todayTotal = getTodayTotal();
  const threshold = settings.dailyThreshold;
  const percentage = Math.min((todayTotal / threshold) * 100, 100);
  const isOverThreshold = todayTotal > threshold;
  const isNearThreshold = percentage >= 80 && percentage < 100;
  const lastIntake = getLastIntake();

  // Quick add beverages (first 6 templates)
  const quickAddBeverages = BEVERAGE_TEMPLATES.slice(0, 6);

  const handleQuickAdd = (beverage: typeof BEVERAGE_TEMPLATES[0]) => {
    addIntake({
      drinkName: beverage.name,
      caffeineMg: beverage.caffeineMg,
      quantity: 1,
      timestamp: Date.now(),
      category: beverage.category,
    });
  };

  const getStatusColor = () => {
    if (isOverThreshold) return 'var(--amber-red)';
    if (isNearThreshold) return 'var(--near-threshold)';
    return 'var(--amber)';
  };

  const getStatusText = () => {
    if (isOverThreshold) return '⚠️ Threshold Exceeded';
    if (isNearThreshold) return 'Approaching Limit';
    return "You're in the safe zone";
  };

  const formatTime = (timestamp: number) => {
    const date = new Date(timestamp);
    const hours = date.getHours();
    const minutes = date.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    const hour12 = hours % 12 || 12;
    return `${hour12}:${minutes.toString().padStart(2, '0')} ${ampm}`;
  };

  return (
    <div className="relative flex flex-col h-full px-5 pt-6 pb-24 overflow-y-auto">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-2 mb-1">
          <Coffee className="w-6 h-6" style={{ color: 'var(--amber)' }} />
          <h1 className="text-xl" style={{ fontWeight: 600, color: 'var(--off-white)' }}>
            CaffeineSync
          </h1>
        </div>
        <p className="text-sm opacity-60">Track your daily caffeine intake</p>
      </div>

      {/* Circular Progress Indicator */}
      <div className="flex items-center justify-center mb-8">
        <div className="relative w-56 h-56">
          {/* Background Circle */}
          <svg className="w-full h-full transform -rotate-90">
            <circle
              cx="112"
              cy="112"
              r="100"
              stroke="rgba(245, 240, 235, 0.1)"
              strokeWidth="12"
              fill="none"
            />
            {/* Progress Circle */}
            <circle
              cx="112"
              cy="112"
              r="100"
              stroke={getStatusColor()}
              strokeWidth="12"
              fill="none"
              strokeDasharray={`${2 * Math.PI * 100}`}
              strokeDashoffset={`${2 * Math.PI * 100 * (1 - percentage / 100)}`}
              strokeLinecap="round"
              style={{ transition: 'stroke-dashoffset 0.5s ease, stroke 0.3s ease' }}
            />
          </svg>
          
          {/* Center Text */}
          <div className="absolute inset-0 flex flex-col items-center justify-center">
            <div className="text-5xl mb-1" style={{ fontWeight: 700, color: getStatusColor() }}>
              {todayTotal}
            </div>
            <div className="text-sm opacity-60 mb-2">mg / {threshold}mg</div>
            <div 
              className="text-xs px-3 py-1 rounded-full"
              style={{ 
                backgroundColor: 'rgba(245, 240, 235, 0.1)',
                color: getStatusColor(),
                fontWeight: 500
              }}
            >
              {getStatusText()}
            </div>
          </div>
        </div>
      </div>

      {/* Quick Add Section */}
      <div className="mb-6">
        <h3 className="text-sm mb-3 opacity-60" style={{ fontWeight: 500 }}>Quick Add</h3>
        <div className="flex gap-3 overflow-x-auto pb-2">
          {quickAddBeverages.map((beverage) => (
            <button
              key={beverage.name}
              onClick={() => handleQuickAdd(beverage)}
              className="flex-shrink-0 rounded-2xl p-4 min-w-[120px] active:scale-95 transition-transform"
              style={{
                backgroundColor: 'rgba(245, 240, 235, 0.08)',
                border: '1px solid rgba(245, 240, 235, 0.1)',
              }}
            >
              <div className="text-3xl mb-2">{beverage.icon}</div>
              <div className="text-sm mb-1" style={{ fontWeight: 500 }}>
                {beverage.name}
              </div>
              <div className="text-xs opacity-60">{beverage.caffeineMg}mg</div>
            </button>
          ))}
        </div>
      </div>

      {/* Last Intake */}
      {lastIntake && (
        <div 
          className="rounded-2xl p-4 mb-6"
          style={{
            backgroundColor: 'rgba(245, 240, 235, 0.05)',
            border: '1px solid rgba(245, 240, 235, 0.1)',
          }}
        >
          <div className="flex items-start justify-between mb-2">
            <div>
              <div className="text-xs opacity-60 mb-1">Last Intake</div>
              <div className="text-sm" style={{ fontWeight: 500 }}>
                {lastIntake.drinkName} • {lastIntake.caffeineMg * lastIntake.quantity}mg
              </div>
            </div>
            <div className="text-xs opacity-60">{formatTime(lastIntake.timestamp)}</div>
          </div>
        </div>
      )}

      {/* Health Note */}
      <div 
        className="rounded-2xl p-4"
        style={{
          backgroundColor: 'rgba(232, 168, 56, 0.1)',
          border: '1px solid rgba(232, 168, 56, 0.2)',
        }}
      >
        <div className="text-xs" style={{ color: 'var(--amber)', fontWeight: 500 }}>
          💡 Health Tip
        </div>
        <div className="text-sm mt-1 opacity-80">
          Avoid caffeine after 2 PM for better sleep quality
        </div>
      </div>

      {/* Floating Add Button */}
      <button
        onClick={onAddIntake}
        className="absolute bottom-24 right-5 w-14 h-14 rounded-full flex items-center justify-center active:scale-95 transition-transform"
        style={{
          backgroundColor: 'var(--amber)',
          boxShadow: '0 4px 12px rgba(232, 168, 56, 0.4)',
        }}
      >
        <Plus className="w-6 h-6" style={{ color: 'var(--espresso-dark)' }} />
      </button>
    </div>
  );
}