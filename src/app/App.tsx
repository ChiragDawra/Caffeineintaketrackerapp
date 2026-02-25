import { useState } from 'react';
import { Home, Calendar, Settings } from 'lucide-react';
import { HomeScreen } from './components/HomeScreen';
import { CalendarScreen } from './components/CalendarScreen';
import { SettingsScreen } from './components/SettingsScreen';
import { AddIntakeSheet } from './components/AddIntakeSheet';
import { CaffeineProvider } from './context/CaffeineContext';

type Tab = 'home' | 'calendar' | 'settings';

export default function App() {
  const [activeTab, setActiveTab] = useState<Tab>('home');
  const [isAddSheetOpen, setIsAddSheetOpen] = useState(false);

  const tabs = [
    { id: 'home' as Tab, label: 'Home', icon: Home },
    { id: 'calendar' as Tab, label: 'Calendar', icon: Calendar },
    { id: 'settings' as Tab, label: 'Settings', icon: Settings },
  ];

  return (
    <CaffeineProvider>
      <div 
        className="min-h-screen flex items-center justify-center"
        style={{ backgroundColor: '#0A0A0A' }}
      >
        {/* iPhone 15 Pro Frame */}
        <div 
          className="relative overflow-hidden"
          style={{
            width: '393px',
            height: '852px',
            backgroundColor: 'var(--espresso-dark)',
            borderRadius: '48px',
            boxShadow: '0 0 0 12px #1a1a1a, 0 0 60px rgba(0, 0, 0, 0.8)',
          }}
        >
          {/* Dynamic Island / Notch Area */}
          <div 
            className="absolute top-0 left-1/2 transform -translate-x-1/2 z-50 rounded-b-3xl"
            style={{
              width: '126px',
              height: '37px',
              backgroundColor: '#000',
            }}
          />

          {/* Status Bar */}
          <div 
            className="absolute top-0 left-0 right-0 h-12 flex items-end justify-between px-8 pb-1 z-40"
            style={{ color: 'var(--off-white)' }}
          >
            <div className="text-xs" style={{ fontWeight: 500 }}>9:41</div>
            <div className="flex items-center gap-1 text-xs">
              <div>📶</div>
              <div>📡</div>
              <div>🔋</div>
            </div>
          </div>

          {/* Main Content Area */}
          <div className="h-full pt-12">
            {activeTab === 'home' && <HomeScreen onAddIntake={() => setIsAddSheetOpen(true)} />}
            {activeTab === 'calendar' && <CalendarScreen />}
            {activeTab === 'settings' && <SettingsScreen />}
          </div>

          {/* Bottom Tab Bar */}
          <div 
            className="absolute bottom-0 left-0 right-0 flex items-center justify-around px-8 pb-6 pt-2 z-30"
            style={{
              backgroundColor: 'rgba(28, 10, 0, 0.95)',
              backdropFilter: 'blur(20px)',
              borderTop: '1px solid rgba(245, 240, 235, 0.1)',
            }}
          >
            {tabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;

              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className="flex flex-col items-center gap-1 py-2 px-6 transition-all active:scale-95"
                >
                  <div 
                    className="w-6 h-6 flex items-center justify-center"
                    style={{
                      color: isActive ? 'var(--amber)' : 'rgba(245, 240, 235, 0.5)',
                    }}
                  >
                    <Icon 
                      className="w-6 h-6" 
                      fill={isActive ? 'var(--amber)' : 'none'}
                      strokeWidth={isActive ? 0 : 2}
                    />
                  </div>
                  <span 
                    className="text-xs"
                    style={{
                      fontWeight: isActive ? 600 : 400,
                      color: isActive ? 'var(--amber)' : 'rgba(245, 240, 235, 0.5)',
                    }}
                  >
                    {tab.label}
                  </span>
                </button>
              );
            })}
          </div>

          {/* Add Intake Bottom Sheet */}
          <AddIntakeSheet 
            isOpen={isAddSheetOpen} 
            onClose={() => setIsAddSheetOpen(false)} 
          />
        </div>
      </div>
    </CaffeineProvider>
  );
}