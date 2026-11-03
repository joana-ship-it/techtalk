import { useState, useEffect } from 'react';
import { supabase } from '../lib/supabase';
import SignIn from './SignIn';

// Shows the sign-in screen until there is a session, so the dashboard
// (and its data loading) only starts once someone has signed in.
export default function AuthGate({ children }) {
  const [session, setSession] = useState(undefined);

  useEffect(() => {
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, s) => setSession(s));
    return () => subscription.unsubscribe();
  }, []);

  if (session === undefined) return <div className="min-h-screen bg-black" />;
  if (!session) return <SignIn />;
  return children;
}
