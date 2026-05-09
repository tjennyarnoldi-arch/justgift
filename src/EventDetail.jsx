import React, { useState, useEffect } from 'react';
import { useParams, Link } from 'react-router-dom';
import { supabase } from './supabaseClient';

export const EventDetail = ({ session }) => {
  const { id } = useParams();
  const [event, setEvent] = useState(null);
  const [gifts, setGifts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showGiftForm, setShowGiftForm] = useState(false);
  
  // Gift Form State
  const [giftData, setGiftData] = useState({ name: '', price: '', url: '', image_url: '', description: '' });

  useEffect(() => {
    fetchEventAndGifts();
  }, [id]);

  const fetchEventAndGifts = async () => {
    setLoading(true);
    // Fetch event
    const { data: eventData } = await supabase.from('events').select('*').eq('id', id).single();
    if (eventData) setEvent(eventData);

    // Fetch gifts
    const { data: giftsData } = await supabase.from('gifts').select('*').eq('event_id', id).order('created_at', { ascending: false });
    if (giftsData) setGifts(giftsData);
    
    setLoading(false);
  };

  const handleAddGift = async (e) => {
    e.preventDefault();
    const { data, error } = await supabase.from('gifts').insert([{
      ...giftData,
      event_id: id,
      price: giftData.price ? parseFloat(giftData.price) : null
    }]).select();

    if (!error && data) {
      setGifts([data[0], ...gifts]);
      setShowGiftForm(false);
      setGiftData({ name: '', price: '', url: '', image_url: '', description: '' });
    } else {
      alert("Errore aggiunta regalo: " + error?.message);
    }
  };

  if (loading) return <div className="page-container"><p>Caricamento lista...</p></div>;
  if (!event) return <div className="page-container"><p>Evento non trovato.</p></div>;

  const isCreator = session?.user?.id === event.creator_id;
  const shareUrl = window.location.href;

  return (
    <div className="page-container animate-fade-in">
      <header className="page-header" style={{ flexWrap: 'wrap', gap: '1rem' }}>
        <div>
          <h2>{event.title}</h2>
          <p className="text-secondary">
            {new Date(event.event_date).toLocaleDateString('it-IT')} • {gifts.length} Regali
          </p>
        </div>
        <div style={{ display: 'flex', gap: '1rem' }}>
          <button className="btn-secondary" onClick={() => { navigator.clipboard.writeText(shareUrl); alert('Link copiato!'); }}>
            Copia Link
          </button>
          {isCreator && (
            <button className="btn-primary" onClick={() => setShowGiftForm(!showGiftForm)}>
              {showGiftForm ? 'Annulla' : '+ Aggiungi Regalo'}
            </button>
          )}
        </div>
      </header>

      {showGiftForm && isCreator && (
        <form className="auth-card" style={{ maxWidth: '100%', marginBottom: '2rem' }} onSubmit={handleAddGift}>
          <h3>Aggiungi un nuovo Regalo</h3>
          <div className="auth-form mt-1">
            <div className="form-group">
              <label>Nome Regalo</label>
              <input required value={giftData.name} onChange={e => setGiftData({...giftData, name: e.target.value})} />
            </div>
            <div className="form-group">
              <label>Link all'acquisto (es. Amazon URL)</label>
              <input required type="url" value={giftData.url} onChange={e => setGiftData({...giftData, url: e.target.value})} />
            </div>
            <div className="form-group">
              <label>URL Immagine (Opzionale)</label>
              <input type="url" placeholder="https://..." value={giftData.image_url} onChange={e => setGiftData({...giftData, image_url: e.target.value})} />
            </div>
            <div className="form-group">
              <label>Prezzo Indicativo (Opzionale)</label>
              <input type="number" step="0.01" value={giftData.price} onChange={e => setGiftData({...giftData, price: e.target.value})} />
            </div>
            <button className="btn-primary" type="submit">Aggiungi alla Lista</button>
          </div>
        </form>
      )}

      {gifts.length === 0 ? (
        <div className="empty-state">
          <div className="empty-state-icon">🎁</div>
          <h3>La lista è ancora vuota</h3>
          {isCreator ? <p>Inizia ad aggiungere i regali che desideri ricevere!</p> : <p>Il festeggiato non ha ancora inserito regali.</p>}
        </div>
      ) : (
        <div className="gifts-grid">
          {gifts.map(gift => {
            // Is it available or reserved?
            // Note: If you are the creator, you shouldn't see WHO reserved it, but you might want to know it's reserved to avoid removing it.
            // But per specs, the creator sees "purchased" without knowing who.
            const isAvailable = gift.status === 'available';
            
            return (
              <div key={gift.id} className={`gift-card ${!isAvailable ? 'reserved' : ''}`}>
                <div className="gift-image-placeholder" style={{ 
                  backgroundImage: `url(${gift.image_url})`, 
                  backgroundSize: 'cover', 
                  backgroundPosition: 'center' 
                }}>
                  {!gift.image_url && "📷 Foto"}
                </div>
                <div className="gift-info">
                  <h3>{gift.name}</h3>
                  {gift.price && <p className="price">€ {gift.price}</p>}
                  
                  {isAvailable ? (
                    <Link to={`/gift/${gift.id}`} className="btn-primary w-full mt-1" style={{ textAlign: 'center' }}>
                      Vedi Dettagli
                    </Link>
                  ) : (
                    <button className="btn-secondary w-full mt-1" disabled>Già Prenotato</button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};
