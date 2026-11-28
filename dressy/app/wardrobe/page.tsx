'use client'
import { useEffect, useState } from 'react'
import { supabase } from '@/lib/supabase/client'
type Opt = { id: number; name: string }
type Cloth = { id: string; name: string; image_path: string; categories: Opt | null; colors: Opt | null; url?: string }
export default function Wardrobe() {
  const [items, setItems] = useState<Cloth[]>([])
  const [cats, setCats] = useState<Opt[]>([]); const [cols, setCols] = useState<Opt[]>([])
  const [name, setName] = useState(''); const [cat, setCat] = useState(''); const [col, setCol] = useState('')
  const [file, setFile] = useState<File | null>(null); const [msg, setMsg] = useState('')

  async function load() {
    const { data } = await supabase.from('clothes').select('id,name,image_path,categories(id,name),colors(id,name)').order('created_at', { ascending: false })
    const rows = (data ?? []) as unknown as Cloth[]
    const { data: signed } = await supabase.storage.from('clothes').createSignedUrls(rows.map(r => r.image_path), 3600)
    setItems(rows.map((r, i) => ({ ...r, url: signed?.[i]?.signedUrl })))
  }
  useEffect(() => {
    supabase.from('categories').select('id,name').then(r => setCats(r.data ?? []))
    supabase.from('colors').select('id,name').then(r => setCols(r.data ?? []))
    load()
  }, [])

  async function add() {
    if (!file || !name || !cat) return setMsg('Lengkapi nama, kategori, dan foto.')
    if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type) || file.size > 5 * 1024 * 1024)
      return setMsg('Foto harus JPG/PNG/WEBP dan maksimal 5 MB.')
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return
    const ext = file.type.split('/')[1]
    const path = `${user.id}/${crypto.randomUUID()}.${ext}`
    const up = await supabase.storage.from('clothes').upload(path, file)
    if (up.error) return setMsg('Upload gagal: ' + up.error.message)
    const { error } = await supabase.from('clothes').insert({ name, category_id: +cat, color_id: col ? +col : null, image_path: path })
    if (error) return setMsg(error.message)
    setName(''); setFile(null); setMsg('Tersimpan!'); load()
  }
  async function remove(c: Cloth) {
    await supabase.storage.from('clothes').remove([c.image_path])
    await supabase.from('clothes').delete().eq('id', c.id); load()
  }
  async function logout() { await supabase.auth.signOut(); window.location.href = '/login' }

  return (<div>
    <h1>Digital Wardrobe</h1>
    <input placeholder="Nama pakaian" value={name} onChange={e => setName(e.target.value)} />
    <select value={cat} onChange={e => setCat(e.target.value)}><option value="">Kategori</option>{cats.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}</select>
    <select value={col} onChange={e => setCol(e.target.value)}><option value="">Warna</option>{cols.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}</select>
    <input type="file" accept="image/jpeg,image/png,image/webp" onChange={e => setFile(e.target.files?.[0] ?? null)} />
    <button onClick={add}>Tambah Pakaian</button> <p>{msg}</p>
    <div className="grid">{items.map(c => (<div className="card" key={c.id}>
      {c.url && <img src={c.url} alt={c.name} />}
      <b>{c.name}</b><br /><small>{c.categories?.name} · {c.colors?.name ?? '-'}</small>
      <button className="alt" onClick={() => remove(c)}>Hapus</button></div>))}</div>
    <button className="alt" style={{ marginTop: 24 }} onClick={logout}>Keluar</button>
  </div>)
}
