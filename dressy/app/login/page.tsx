'use client'
import { useState } from 'react'
import { supabase } from '@/lib/supabase/client'
export default function Login() {
  const [email, setEmail] = useState(''); const [password, setPassword] = useState('')
  const [msg, setMsg] = useState('')
  async function signIn() {
    const { error } = await supabase.auth.signInWithPassword({ email, password })
    if (error) setMsg('Email atau password salah.'); else window.location.href = '/wardrobe'
  }
  async function signUp() {
    const { error } = await supabase.auth.signUp({ email, password,
      options: { emailRedirectTo: `${location.origin}/wardrobe` } })
    setMsg(error ? error.message : 'Berhasil! Cek email Anda untuk verifikasi.')
  }
  async function reset() {
    await supabase.auth.resetPasswordForEmail(email, { redirectTo: `${location.origin}/login` })
    setMsg('Jika email terdaftar, tautan reset sudah dikirim.')
  }
  return (<div>
    <h1>DRESSY</h1><p>Digital Recommendation and Smart Style for You</p>
    <input placeholder="Email" type="email" value={email} onChange={e => setEmail(e.target.value)} />
    <input placeholder="Password (min. 8 karakter)" type="password" value={password} onChange={e => setPassword(e.target.value)} />
    <button onClick={signIn}>Masuk</button>
    <button className="alt" onClick={signUp}>Daftar</button>
    <button className="alt" onClick={reset}>Lupa password</button>
    <p>{msg}</p></div>)
}
