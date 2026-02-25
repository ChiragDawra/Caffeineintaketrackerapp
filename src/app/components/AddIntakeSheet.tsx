import { useState } from 'react';
import { X, Plus, Minus } from 'lucide-react';
import { BEVERAGE_TEMPLATES } from '../types/caffeine';
import { useCaffeine } from '../context/CaffeineContext';

interface AddIntakeSheetProps {
  isOpen: boolean;
  onClose: () => void;
}

type Category = 'coffee' | 'beverage' | 'cold';

export function AddIntakeSheet({ isOpen, onClose }: AddIntakeSheetProps) {
  const { addIntake } = useCaffeine();
  const [selectedCategory, setSelectedCategory] = useState<Category>('coffee');
  const [selectedBeverage, setSelectedBeverage] = useState(BEVERAGE_TEMPLATES[0]);
  const [quantity, setQuantity] = useState(1);
  const [selectedTime, setSelectedTime] = useState(() => {
    const now = new Date();
    const hours = now.getHours().toString().padStart(2, '0');
    const minutes = now.getMinutes().toString().padStart(2, '0');
    return `${hours}:${minutes}`;
  });

  const categories = [
    { value: 'coffee' as Category, label: 'Coffee', icon: '☕' },
    { value: 'beverage' as Category, label: 'Beverage', icon: '🧃' },
    { value: 'cold' as Category, label: 'Cold Drink', icon: '🥤' },
  ];

  const filteredBeverages = BEVERAGE_TEMPLATES.filter(
    b => b.category === selectedCategory
  );

  const handleLog = () => {
    const [hours, minutes] = selectedTime.split(':').map(Number);
    const timestamp = new Date();
    timestamp.setHours(hours, minutes, 0, 0);

    addIntake({
      drinkName: selectedBeverage.name,
      caffeineMg: selectedBeverage.caffeineMg,
      quantity,
      timestamp: timestamp.getTime(),
      category: selectedBeverage.category,
    });

    onClose();
    setQuantity(1);
  };

  if (!isOpen) return null;

  return (
    <>
      {/* Backdrop */}
      <div 
        className="fixed inset-0 bg-black/50 z-40 transition-opacity"
        onClick={onClose}
        style={{ backdropFilter: 'blur(4px)' }}
      />

      {/* Bottom Sheet */}
      <div 
        className="fixed bottom-0 left-0 right-0 z-50 rounded-t-3xl overflow-hidden"
        style={{
          backgroundColor: '#2A1808',
          maxHeight: '85vh',
          boxShadow: '0 -4px 24px rgba(0, 0, 0, 0.3)',
        }}
      >
        {/* Handle Bar */}
        <div className="flex justify-center pt-3 pb-2">
          <div 
            className="w-10 h-1 rounded-full"
            style={{ backgroundColor: 'rgba(245, 240, 235, 0.3)' }}
          />
        </div>

        {/* Header */}
        <div className="flex items-center justify-between px-5 py-3 border-b" style={{ borderColor: 'rgba(245, 240, 235, 0.1)' }}>
          <h2 className="text-xl" style={{ fontWeight: 600 }}>Log Intake</h2>
          <button
            onClick={onClose}
            className="w-8 h-8 rounded-full flex items-center justify-center"
            style={{ backgroundColor: 'rgba(245, 240, 235, 0.1)' }}
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Content */}
        <div className="overflow-y-auto" style={{ maxHeight: 'calc(85vh - 180px)' }}>
          {/* Category Selector */}
          <div className="px-5 py-4">
            <div className="flex gap-2">
              {categories.map((cat) => (
                <button
                  key={cat.value}
                  onClick={() => {
                    setSelectedCategory(cat.value);
                    const firstBeverage = BEVERAGE_TEMPLATES.find(b => b.category === cat.value);
                    if (firstBeverage) setSelectedBeverage(firstBeverage);
                  }}
                  className="flex-1 py-2.5 px-3 rounded-xl text-sm transition-all"
                  style={{
                    backgroundColor: selectedCategory === cat.value 
                      ? 'var(--amber)' 
                      : 'rgba(245, 240, 235, 0.08)',
                    color: selectedCategory === cat.value 
                      ? 'var(--espresso-dark)' 
                      : 'var(--off-white)',
                    fontWeight: selectedCategory === cat.value ? 600 : 500,
                  }}
                >
                  <span className="mr-1">{cat.icon}</span>
                  {cat.label}
                </button>
              ))}
            </div>
          </div>

          {/* Beverage List */}
          <div className="px-5 pb-4">
            <div className="space-y-2">
              {filteredBeverages.map((beverage) => (
                <button
                  key={beverage.name}
                  onClick={() => setSelectedBeverage(beverage)}
                  className="w-full flex items-center justify-between p-4 rounded-xl transition-all"
                  style={{
                    backgroundColor: selectedBeverage.name === beverage.name
                      ? 'rgba(232, 168, 56, 0.15)'
                      : 'rgba(245, 240, 235, 0.05)',
                    border: `1px solid ${selectedBeverage.name === beverage.name
                      ? 'var(--amber)'
                      : 'rgba(245, 240, 235, 0.1)'}`,
                  }}
                >
                  <div className="flex items-center gap-3">
                    <div className="text-2xl">{beverage.icon}</div>
                    <div className="text-left">
                      <div className="text-sm" style={{ fontWeight: 500 }}>{beverage.name}</div>
                      <div className="text-xs opacity-60">{beverage.caffeineMg}mg per serving</div>
                    </div>
                  </div>
                  {selectedBeverage.name === beverage.name && (
                    <div 
                      className="w-6 h-6 rounded-full flex items-center justify-center"
                      style={{ backgroundColor: 'var(--amber)' }}
                    >
                      <div className="w-2 h-2 rounded-full" style={{ backgroundColor: 'var(--espresso-dark)' }} />
                    </div>
                  )}
                </button>
              ))}
            </div>
          </div>

          {/* Quantity Stepper */}
          <div className="px-5 pb-4">
            <div className="text-xs mb-2 opacity-60" style={{ fontWeight: 500 }}>Quantity</div>
            <div className="flex items-center justify-between p-4 rounded-xl" style={{ backgroundColor: 'rgba(245, 240, 235, 0.05)' }}>
              <button
                onClick={() => setQuantity(Math.max(1, quantity - 1))}
                disabled={quantity <= 1}
                className="w-10 h-10 rounded-full flex items-center justify-center transition-all active:scale-95"
                style={{
                  backgroundColor: quantity > 1 ? 'var(--amber)' : 'rgba(245, 240, 235, 0.1)',
                  opacity: quantity > 1 ? 1 : 0.5,
                }}
              >
                <Minus className="w-5 h-5" style={{ color: quantity > 1 ? 'var(--espresso-dark)' : 'var(--off-white)' }} />
              </button>
              
              <div className="flex items-center gap-2">
                <span className="text-2xl" style={{ fontWeight: 600 }}>{quantity}</span>
                <span className="text-sm opacity-60">
                  cup{quantity !== 1 ? 's' : ''} • {selectedBeverage.caffeineMg * quantity}mg total
                </span>
              </div>

              <button
                onClick={() => setQuantity(quantity + 1)}
                className="w-10 h-10 rounded-full flex items-center justify-center transition-all active:scale-95"
                style={{ backgroundColor: 'var(--amber)' }}
              >
                <Plus className="w-5 h-5" style={{ color: 'var(--espresso-dark)' }} />
              </button>
            </div>
          </div>

          {/* Time Picker */}
          <div className="px-5 pb-6">
            <div className="text-xs mb-2 opacity-60" style={{ fontWeight: 500 }}>Time</div>
            <input
              type="time"
              value={selectedTime}
              onChange={(e) => setSelectedTime(e.target.value)}
              className="w-full p-4 rounded-xl text-base"
              style={{
                backgroundColor: 'rgba(245, 240, 235, 0.05)',
                border: '1px solid rgba(245, 240, 235, 0.1)',
                color: 'var(--off-white)',
                fontWeight: 500,
              }}
            />
          </div>
        </div>

        {/* Log Button */}
        <div 
          className="px-5 py-4 border-t"
          style={{ 
            borderColor: 'rgba(245, 240, 235, 0.1)',
            backgroundColor: '#2A1808',
          }}
        >
          <button
            onClick={handleLog}
            className="w-full py-4 rounded-xl text-base active:scale-98 transition-transform"
            style={{
              backgroundColor: 'var(--amber)',
              color: 'var(--espresso-dark)',
              fontWeight: 600,
            }}
          >
            Log It
          </button>
        </div>
      </div>
    </>
  );
}