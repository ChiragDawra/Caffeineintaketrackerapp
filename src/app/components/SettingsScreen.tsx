import { useState } from 'react';
import { Bell, Clock, Trash2, Target } from 'lucide-react';
import { useCaffeine } from '../context/CaffeineContext';

export function SettingsScreen() {
  const { settings, updateSettings, resetData } = useCaffeine();
  const [showResetConfirm, setShowResetConfirm] = useState(false);

  const handleThresholdChange = (value: number) => {
    updateSettings({ ...settings, dailyThreshold: value });
  };

  const handleNotificationToggle = () => {
    updateSettings({ 
      ...settings, 
      notificationsEnabled: !settings.notificationsEnabled 
    });
  };

  const handleCutoffTimeChange = (time: string) => {
    updateSettings({ ...settings, cutoffTime: time });
  };

  const handleReset = () => {
    resetData();
    setShowResetConfirm(false);
  };

  return (
    <div className="flex flex-col h-full overflow-y-auto pb-20">
      {/* Header */}
      <div 
        className="px-5 py-4 border-b"
        style={{ borderColor: 'rgba(245, 240, 235, 0.1)' }}
      >
        <h2 className="text-xl" style={{ fontWeight: 600 }}>Settings</h2>
        <p className="text-sm opacity-60 mt-1">Customize your caffeine tracking</p>
      </div>

      {/* Settings List */}
      <div className="px-5 py-4 space-y-4">
        {/* Daily Threshold */}
        <div 
          className="rounded-2xl p-5"
          style={{
            backgroundColor: 'rgba(245, 240, 235, 0.05)',
            border: '1px solid rgba(245, 240, 235, 0.1)',
          }}
        >
          <div className="flex items-center gap-3 mb-4">
            <div 
              className="w-10 h-10 rounded-xl flex items-center justify-center"
              style={{ backgroundColor: 'rgba(232, 168, 56, 0.2)' }}
            >
              <Target className="w-5 h-5" style={{ color: 'var(--amber)' }} />
            </div>
            <div className="flex-1">
              <div className="text-sm" style={{ fontWeight: 500 }}>Daily Threshold</div>
              <div className="text-xs opacity-60">Safe caffeine limit per day</div>
            </div>
          </div>

          <div className="space-y-3">
            {/* Slider */}
            <input
              type="range"
              min="200"
              max="600"
              step="50"
              value={settings.dailyThreshold}
              onChange={(e) => handleThresholdChange(Number(e.target.value))}
              className="w-full h-2 rounded-full appearance-none cursor-pointer"
              style={{
                background: `linear-gradient(to right, var(--amber) 0%, var(--amber) ${((settings.dailyThreshold - 200) / 400) * 100}%, rgba(245, 240, 235, 0.1) ${((settings.dailyThreshold - 200) / 400) * 100}%, rgba(245, 240, 235, 0.1) 100%)`,
              }}
            />

            <div className="flex items-center justify-between">
              <div className="text-2xl" style={{ fontWeight: 600, color: 'var(--amber)' }}>
                {settings.dailyThreshold}mg
              </div>
              <div 
                className="text-xs px-3 py-1.5 rounded-full"
                style={{
                  backgroundColor: settings.dailyThreshold === 400 
                    ? 'rgba(76, 175, 80, 0.2)' 
                    : 'rgba(245, 240, 235, 0.1)',
                  color: settings.dailyThreshold === 400 
                    ? '#4CAF50' 
                    : 'var(--off-white)',
                }}
              >
                {settings.dailyThreshold === 400 ? '✓ Recommended' : 'Custom'}
              </div>
            </div>

            <div className="text-xs opacity-60">
              Range: 200mg - 600mg • Recommended: 400mg
            </div>
          </div>
        </div>

        {/* Notifications */}
        <div 
          className="rounded-2xl p-5"
          style={{
            backgroundColor: 'rgba(245, 240, 235, 0.05)',
            border: '1px solid rgba(245, 240, 235, 0.1)',
          }}
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div 
                className="w-10 h-10 rounded-xl flex items-center justify-center"
                style={{ backgroundColor: 'rgba(232, 168, 56, 0.2)' }}
              >
                <Bell className="w-5 h-5" style={{ color: 'var(--amber)' }} />
              </div>
              <div>
                <div className="text-sm" style={{ fontWeight: 500 }}>Threshold Alerts</div>
                <div className="text-xs opacity-60">Notify when limit is reached</div>
              </div>
            </div>

            {/* Toggle Switch */}
            <button
              onClick={handleNotificationToggle}
              className="relative w-12 h-7 rounded-full transition-colors"
              style={{
                backgroundColor: settings.notificationsEnabled 
                  ? 'var(--amber)' 
                  : 'rgba(245, 240, 235, 0.2)',
              }}
            >
              <div 
                className="absolute top-1 w-5 h-5 rounded-full transition-transform"
                style={{
                  backgroundColor: settings.notificationsEnabled 
                    ? 'var(--espresso-dark)' 
                    : 'var(--off-white)',
                  transform: settings.notificationsEnabled 
                    ? 'translateX(26px)' 
                    : 'translateX(4px)',
                }}
              />
            </button>
          </div>
        </div>

        {/* Cutoff Time */}
        <div 
          className="rounded-2xl p-5"
          style={{
            backgroundColor: 'rgba(245, 240, 235, 0.05)',
            border: '1px solid rgba(245, 240, 235, 0.1)',
          }}
        >
          <div className="flex items-center gap-3 mb-4">
            <div 
              className="w-10 h-10 rounded-xl flex items-center justify-center"
              style={{ backgroundColor: 'rgba(232, 168, 56, 0.2)' }}
            >
              <Clock className="w-5 h-5" style={{ color: 'var(--amber)' }} />
            </div>
            <div className="flex-1">
              <div className="text-sm" style={{ fontWeight: 500 }}>Cutoff Time</div>
              <div className="text-xs opacity-60">No caffeine after this time</div>
            </div>
          </div>

          <input
            type="time"
            value={settings.cutoffTime}
            onChange={(e) => handleCutoffTimeChange(e.target.value)}
            className="w-full p-3 rounded-xl text-base"
            style={{
              backgroundColor: 'rgba(245, 240, 235, 0.05)',
              border: '1px solid rgba(245, 240, 235, 0.1)',
              color: 'var(--off-white)',
              fontWeight: 500,
            }}
          />
        </div>

        {/* Reset Data */}
        <div 
          className="rounded-2xl p-5"
          style={{
            backgroundColor: 'rgba(232, 83, 56, 0.1)',
            border: '1px solid rgba(232, 83, 56, 0.2)',
          }}
        >
          <div className="flex items-center gap-3 mb-3">
            <div 
              className="w-10 h-10 rounded-xl flex items-center justify-center"
              style={{ backgroundColor: 'rgba(232, 83, 56, 0.2)' }}
            >
              <Trash2 className="w-5 h-5" style={{ color: 'var(--amber-red)' }} />
            </div>
            <div className="flex-1">
              <div className="text-sm" style={{ fontWeight: 500 }}>Reset All Data</div>
              <div className="text-xs opacity-60">Clear all intake logs and reset settings</div>
            </div>
          </div>

          {!showResetConfirm ? (
            <button
              onClick={() => setShowResetConfirm(true)}
              className="w-full py-3 px-4 rounded-xl text-sm transition-all active:scale-98"
              style={{
                backgroundColor: 'rgba(232, 83, 56, 0.2)',
                color: 'var(--amber-red)',
                fontWeight: 500,
              }}
            >
              Reset Data
            </button>
          ) : (
            <div className="space-y-2">
              <div className="text-xs opacity-80 mb-3">
                Are you sure? This action cannot be undone.
              </div>
              <div className="flex gap-2">
                <button
                  onClick={() => setShowResetConfirm(false)}
                  className="flex-1 py-3 px-4 rounded-xl text-sm transition-all"
                  style={{
                    backgroundColor: 'rgba(245, 240, 235, 0.1)',
                    fontWeight: 500,
                  }}
                >
                  Cancel
                </button>
                <button
                  onClick={handleReset}
                  className="flex-1 py-3 px-4 rounded-xl text-sm transition-all active:scale-98"
                  style={{
                    backgroundColor: 'var(--amber-red)',
                    color: 'var(--off-white)',
                    fontWeight: 500,
                  }}
                >
                  Confirm Reset
                </button>
              </div>
            </div>
          )}
        </div>

        {/* App Info */}
        <div 
          className="rounded-2xl p-5 text-center"
          style={{
            backgroundColor: 'rgba(245, 240, 235, 0.02)',
            border: '1px solid rgba(245, 240, 235, 0.05)',
          }}
        >
          <div className="text-3xl mb-2">☕</div>
          <div className="text-sm mb-1" style={{ fontWeight: 500 }}>CaffeineSync</div>
          <div className="text-xs opacity-40">Version 1.0.0</div>
          <div className="text-xs opacity-40 mt-2">
            Fully offline • No data collection
          </div>
        </div>
      </div>
    </div>
  );
}