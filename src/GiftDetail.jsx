import React, { useState, useEffect } from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { supabase } from './supabaseClient';

export const GiftDetail = ({ session }) => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [gift, setGift] = useState(null);
  const [event, setEvent] = useState(null);
  const [loading, setLoading] = useState(true);
  const [reserving, setReserving] = useState(false);
  const [showCopyModal, setShowCopyModal] = useState(false);

  useEffect(() => {
    fetchGiftAndEvent();
  }, [id]);

  const fetchGiftAndEvent = async () => {
    setLoading(true);
    // Fetch gift
    const { data: giftData } = await supabase.from('gifts').select('*').eq('id', id).single();
    if (giftData) {
      setGift(giftData);
      // Fetch event for shipping address
      const { data: eventData } = await supabase.from('events').select('*').eq('id', giftData.event_id).single();
      if (eventData) setEvent(eventData);
    }
    setLoading(false);
  };

  const handleReserve = async () => {
    if (!session) {
      alert("Devi accedere per poter prenotare un regalo.");
      navigate('/login');
      return;
    }
    if (session.user.id === event.creator_id) {
      alert("Sei il creatore della lista, non puoi regalare a te stesso dal lato ospiti!");
      return;
    }

    setReserving(true);
    const { error } = await supabase
      .from('gifts')
      .update({ status: 'reserved', reserved_by: session.user.id })
      .eq('id', gift.id)
      .eq('status', 'available'); // Safety check

    if (!error) {
      setGift({ ...gift, status: 'reserved', reserved_by: session.user.id });
      setShowCopyModal(true);
    } else {
      alert("Errore o regalo già prenotato da qualcun altro.");
      // Refresh to get latest status
      fetchGiftAndEvent();
    }
    setReserving(false);
  };

  const handleCancelReservation = async () => {
    setReserving(true);
    const { error } = await supabase
      .from('gifts')
      .update({ status: 'available', reserved_by: null })
      .eq('id', gift.id)
      .eq('reserved_by', session.user.id);

    if (!error) {
      setGift({ ...gift, status: 'available', reserved_by: null });
      setShowCopyModal(false);
    } else {
      alert("Errore nell'annullamento.");
    }
    setReserving(false);
  };

  if (loading) return <div className="page-container"><p>Caricamento regalo...</p></div>;
  if (!gift || !event) return <div className="page-container"><p>Regalo non trovato.</p></div>;

  const isReservedByMe = gift.status === 'reserved' && gift.reserved_by === session?.user?.id;
  const isAvailable = gift.status === 'available';

  return (
    <div className="page-container animate-fade-in">
      <Link to={`/event/${event.id}`} className="back-link">← Torna alla lista</Link>
      
      <div className="gift-detail-layout">
        <div className="gift-detail-image" style={{ 
          backgroundImage: `url(${gift.image_url})`, 
          backgroundSize: 'cover', 
          backgroundPosition: 'center',
          backgroundColor: 'var(--secondary-color)'
        }}>
          {!gift.image_url && "📷 Immagine del prodotto"}
        </div>
        
        <div className="gift-detail-content">
          <h2>{gift.name}</h2>
          {gift.price && <p className="price-large">€ {gift.price}</p>}
          
          <div className="purchase-box">
            {isAvailable ? (
              <>
                <h3>Vuoi regalare questo articolo?</h3>
                <p>Cliccando il pulsante qui sotto, l'articolo verrà bloccato nella lista e ti mostreremo l'indirizzo di spedizione del festeggiato.</p>
                <button 
                  className="btn-primary btn-large w-full" 
                  onClick={handleReserve}
                  disabled={reserving}
                >
                  {reserving ? 'Prenotazione in corso...' : 'Regala Questo Articolo'}
                </button>
              </>
            ) : isReservedByMe ? (
              <>
                <h3>Hai prenotato questo regalo! 🎉</h3>
                <p>Usa questi dati per effettuare l'acquisto sul sito esterno. Quando sei pronto, clicca sul link qui sotto.</p>
                
                <div style={{ background: '#fff', padding: '1rem', borderRadius: '8px', margin: '1rem 0' }}>
                  <strong>Indirizzo di Spedizione:</strong><br/>
                  <span style={{ fontFamily: 'monospace' }}>{event.shipping_address}</span>
                  <button className="btn-secondary" style={{ padding: '4px 8px', fontSize: '0.8rem', marginLeft: '10px' }} 
                    onClick={() => navigator.clipboard.writeText(event.shipping_address)}>Copia</button>
                </div>
                
                <a href={gift.url} target="_blank" rel="noopener noreferrer" className="btn-primary btn-large w-full" style={{ textAlign: 'center', display: 'block', marginBottom: '1rem' }}>
                  Procedi all'acquisto su sito esterno
                </a>

                <button 
                  className="btn-secondary w-full" 
                  onClick={handleCancelReservation}
                  disabled={reserving}
                >
                  Annulla Prenotazione
                </button>
              </>
            ) : (
              <>
                <h3 style={{ color: 'var(--text-secondary)' }}>Già Prenotato</h3>
                <p>Questo articolo è già stato scelto da un altro invitato.</p>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
