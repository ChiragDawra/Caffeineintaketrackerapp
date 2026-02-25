import { useState, useEffect } from 'react';
import { CaffeineIntake, Settings } from '../types/caffeine';

const STORAGE_KEYS = {
  INTAKES: 'caffeineSync_intakes',
  SETTINGS: 'caffeineSync_settings',
};

const DEFAULT_SETTINGS: Settings = {
  dailyThreshold: 400,
  notificationsEnabled: false,
  cutoffTime: '14:00',
};

export function useCaffeineData() {
  const [intakes, setIntakes] = useState<CaffeineIntake[]>([]);
  const [settings, setSettings] = useState<Settings>(DEFAULT_SETTINGS);

  // Load data from localStorage on mount
  useEffect(() => {
    const savedIntakes = localStorage.getItem(STORAGE_KEYS.INTAKES);
    const savedSettings = localStorage.getItem(STORAGE_KEYS.SETTINGS);

    if (savedIntakes) {
      try {
        setIntakes(JSON.parse(savedIntakes));
      } catch (e) {
        console.error('Error parsing intakes:', e);
      }
    }

    if (savedSettings) {
      try {
        setSettings(JSON.parse(savedSettings));
      } catch (e) {
        console.error('Error parsing settings:', e);
      }
    }
  }, []);

  // Save intakes to localStorage
  const saveIntakes = (newIntakes: CaffeineIntake[]) => {
    setIntakes(newIntakes);
    localStorage.setItem(STORAGE_KEYS.INTAKES, JSON.stringify(newIntakes));
  };

  // Save settings to localStorage
  const saveSettings = (newSettings: Settings) => {
    setSettings(newSettings);
    localStorage.setItem(STORAGE_KEYS.SETTINGS, JSON.stringify(newSettings));
  };

  // Add new intake
  const addIntake = (intake: Omit<CaffeineIntake, 'id'>) => {
    const newIntake: CaffeineIntake = {
      ...intake,
      id: Date.now().toString(),
    };
    saveIntakes([...intakes, newIntake]);
  };

  // Delete intake
  const deleteIntake = (id: string) => {
    saveIntakes(intakes.filter(i => i.id !== id));
  };

  // Get today's intakes
  const getTodayIntakes = () => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const todayTimestamp = today.getTime();

    return intakes.filter(i => i.timestamp >= todayTimestamp);
  };

  // Get total caffeine for today
  const getTodayTotal = () => {
    return getTodayIntakes().reduce((sum, intake) => {
      return sum + (intake.caffeineMg * intake.quantity);
    }, 0);
  };

  // Get intakes for a specific date
  const getIntakesForDate = (date: Date) => {
    const startOfDay = new Date(date);
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date(date);
    endOfDay.setHours(23, 59, 59, 999);

    return intakes.filter(i => 
      i.timestamp >= startOfDay.getTime() && 
      i.timestamp <= endOfDay.getTime()
    );
  };

  // Get total for a specific date
  const getTotalForDate = (date: Date) => {
    return getIntakesForDate(date).reduce((sum, intake) => {
      return sum + (intake.caffeineMg * intake.quantity);
    }, 0);
  };

  // Reset all data
  const resetData = () => {
    saveIntakes([]);
    saveSettings(DEFAULT_SETTINGS);
  };

  // Get last intake
  const getLastIntake = () => {
    if (intakes.length === 0) return null;
    return [...intakes].sort((a, b) => b.timestamp - a.timestamp)[0];
  };

  return {
    intakes,
    settings,
    addIntake,
    deleteIntake,
    updateSettings: saveSettings,
    getTodayIntakes,
    getTodayTotal,
    getIntakesForDate,
    getTotalForDate,
    resetData,
    getLastIntake,
  };
}
