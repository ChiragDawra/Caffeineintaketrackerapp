import { createContext, useContext, ReactNode } from 'react';
import { useCaffeineData } from '../hooks/useCaffeineData';

type CaffeineContextType = ReturnType<typeof useCaffeineData>;

const CaffeineContext = createContext<CaffeineContextType | undefined>(undefined);

export function CaffeineProvider({ children }: { children: ReactNode }) {
  const caffeineData = useCaffeineData();

  return (
    <CaffeineContext.Provider value={caffeineData}>
      {children}
    </CaffeineContext.Provider>
  );
}

export function useCaffeine() {
  const context = useContext(CaffeineContext);
  if (!context) {
    throw new Error('useCaffeine must be used within CaffeineProvider');
  }
  return context;
}
