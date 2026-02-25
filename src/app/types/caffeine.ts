export interface CaffeineIntake {
  id: string;
  drinkName: string;
  caffeineMg: number;
  quantity: number;
  timestamp: number;
  category: 'coffee' | 'beverage' | 'cold';
}

export interface Settings {
  dailyThreshold: number;
  notificationsEnabled: boolean;
  cutoffTime: string;
}

export interface BeverageTemplate {
  name: string;
  caffeineMg: number;
  category: 'coffee' | 'beverage' | 'cold';
  icon: string;
}

export const BEVERAGE_TEMPLATES: BeverageTemplate[] = [
  // Coffee
  { name: 'Espresso', caffeineMg: 64, category: 'coffee', icon: '☕' },
  { name: 'Americano', caffeineMg: 95, category: 'coffee', icon: '☕' },
  { name: 'Latte', caffeineMg: 75, category: 'coffee', icon: '☕' },
  { name: 'Cappuccino', caffeineMg: 80, category: 'coffee', icon: '☕' },
  { name: 'Cold Brew', caffeineMg: 200, category: 'coffee', icon: '☕' },
  { name: 'Drip Coffee', caffeineMg: 120, category: 'coffee', icon: '☕' },
  
  // Beverages
  { name: 'Black Tea', caffeineMg: 47, category: 'beverage', icon: '🍵' },
  { name: 'Green Tea', caffeineMg: 28, category: 'beverage', icon: '🍵' },
  { name: 'Matcha', caffeineMg: 70, category: 'beverage', icon: '🍵' },
  { name: 'Chai Latte', caffeineMg: 50, category: 'beverage', icon: '🍵' },
  
  // Cold Drinks
  { name: 'Energy Drink', caffeineMg: 160, category: 'cold', icon: '🧃' },
  { name: 'Soda (Cola)', caffeineMg: 34, category: 'cold', icon: '🥤' },
  { name: 'Iced Coffee', caffeineMg: 165, category: 'cold', icon: '🧊' },
  { name: 'Monster Energy', caffeineMg: 160, category: 'cold', icon: '🧃' },
  { name: 'Red Bull', caffeineMg: 80, category: 'cold', icon: '🧃' },
];
