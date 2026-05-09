import React, { useState, useEffect } from 'react';
import { BrowserRouter, Routes, Route, Link, useNavigate } from 'react-router-dom';
import { supabase } from './supabaseClient';
import { Dashboard } from './Dashboard.jsx';
import { EventDetail } from './EventDetail.jsx';
import { GiftDetail } from './GiftDetail.jsx';
import { Login } from './Login.jsx';
import './index.css';
const Navbar = ({ session }) => {
  const handleLogout = async () => {
    await supabase.auth.signOut();
  };

  return (
    <header className="navbar">
      <Link to="/" className="logo">
        <span className="logo-icon">🎁</span> GiftRegistry
      </Link>
      <nav className="nav-links">
        {session ? (
          <>
            <Link to="/dashboard" className="btn-primary">Le mie Liste</Link>
            <button onClick={handleLogout} className="btn-secondary">Esci</button>
          </>
        ) : (
          <Link to="/login" className="btn-primary">Accedi</Link>
        )}
      </nav>
    </header>
  );
};

// Pagine Segnaposto
const Home = () => (
  <div className="hero animate-fade-in">
    <div className="hero-content">
      <h1 className="hero-title">Gestisci i tuoi regali senza stress.</h1>
      <p className="hero-subtitle">
        Crea la tua lista dei desideri, invitala agli amici e ricevi esattamente quello che vuoi. 
        Mantenendo la sorpresa su chi ti ha fatto il regalo!
      </p>
      <div className="hero-actions">
        <Link to="/dashboard" className="btn-primary btn-large">Crea la tua prima lista</Link>
        <Link to="/demo" className="btn-secondary btn-large">Guarda come funziona</Link>
      </div>
    </div>
  </div>
);

// App function begins here

function App() {
  const [session, setSession] = useState(null);

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session);
    });

    return () => subscription.unsubscribe();
  }, []);

  return (
    <BrowserRouter>
      <div className="app-container">
        <Navbar session={session} />
        <main className="main-content">
          <Routes>
            <Route path="/" element={<Home />} />
            <Route path="/dashboard" element={<Dashboard session={session} />} />
            <Route path="/login" element={<Login session={session} />} />
            <Route path="/event/:id" element={<EventDetail session={session} />} />
            <Route path="/gift/:id" element={<GiftDetail session={session} />} />
          </Routes>
        </main>
      </div>
    </BrowserRouter>
  );
}

export default App;
