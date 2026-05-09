import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { supabase } from './supabaseClient';

export const Dashboard = ({ session }) => {
  const [events, setEvents] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [formData, setFormData] = useState({ title: '', event_date: '', shipping_address: '' });

  useEffect(() => {
    if (session) fetchEvents();
  }, [session]);

  const fetchEvents = async () => {
    setLoading(true);
    const { data, error } = await supabase
      .from('events')
      .select('*')
      .eq('creator_id', session?.user?.id)
      .order('created_at', { ascending: false });
      
    if (!error && data) setEvents(data);
    setLoading(false);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    const { data, error } = await supabase
      .from('events')
      .insert([{ ...formData, creator_id: session.user.id }])
      .select();
      
    if (!error && data) {
      setEvents([data[0], ...events]);
      setShowForm(false);
      setFormData({ title: '', event_date: '', shipping_address: '' });
    } else {
      alert("Errore: " + error?.message);
    }
  };

  if (!session) {
    return (
      <div className="page-container flex-center animate-fade-in">
        <div className="empty-state">
          <h3>Devi effettuare l'accesso</h3>
          <p>Accedi per visualizzare o creare le tue liste regali.</p>
          <Link to="/login" className="btn-primary mt-1">Vai al Login</Link>
        </div>
      </div>
    );
  }

  return (
    <div className="page-container animate-fade-in">
      <header className="page-header">
        <h2>Le mie Liste Regalo</h2>
        <button className="btn-primary" onClick={() => setShowForm(!showForm)}>
          {showForm ? 'Annulla' : '+ Nuova Lista'}
        </button>
      </header>

      {showForm && (
        <form className="auth-card" style={{ maxWidth: '100%', marginBottom: '2rem' }} onSubmit={handleSubmit}>
          <h3>Crea Nuova Lista</h3>
          <div className="auth-form mt-1">
            <div className="form-group">
              <label>Nome Evento (es. Laurea di Marco)</label>
              <input required value={formData.title} onChange={e => setFormData({...formData, title: e.target.value})} />
            </div>
            <div className="form-group">
              <label>Data Evento</label>
              <input type="date" required value={formData.event_date} onChange={e => setFormData({...formData, event_date: e.target.value})} />
            </div>
            <div className="form-group">
              <label>Indirizzo di Spedizione (Nascosto agli amici fino all'acquisto)</label>
              <input required placeholder="Via Roma 1, Milano..." value={formData.shipping_address} onChange={e => setFormData({...formData, shipping_address: e.target.value})} />
            </div>
            <button className="btn-primary" type="submit">Salva Lista</button>
          </div>
        </form>
      )}

      {loading ? (
        <p>Caricamento liste...</p>
      ) : events.length === 0 ? (
        <div className="empty-state">
          <div className="empty-state-icon">📝</div>
          <h3>Non hai ancora creato nessuna lista</h3>
          <p>Inizia a creare una lista per il tuo prossimo evento!</p>
        </div>
      ) : (
        <div className="gifts-grid">
          {events.map(ev => (
            <div key={ev.id} className="gift-card" style={{ padding: '1.5rem' }}>
              <h3 style={{ fontSize: '1.25rem', marginBottom: '0.5rem' }}>{ev.title}</h3>
              <p className="text-secondary mb-1">Data: {new Date(ev.event_date).toLocaleDateString('it-IT')}</p>
              <div style={{ marginTop: 'auto', paddingTop: '1rem' }}>
                <Link to={`/event/${ev.id}`} className="btn-secondary w-full" style={{ textAlign: 'center' }}>
                  Gestisci Regali
                </Link>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
