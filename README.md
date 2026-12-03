# Bless OS - Vercel + Security

Is folder mein: Bless OS, Install button, login, device security, report, Privacy page.

## Hissa A: Vercel par live karo
1. github.com par naya repository banao (naam: bless-os). "uploading an existing file" se is folder ki SAARI files aur icons folder daalo. Commit karo.
2. vercel.com > Add New > Project > apna repository chuno. Framework Preset "Other". Deploy dabao.
3. Aapko ek link milega (jaise bless-os.vercel.app).
Bina Hissa B ke bhi app chalega (bina login ke, sirf install wala version).

## Hissa B: Login aur security chalu karo (Supabase)
1. supabase.com par ek NAYA project banao (naam: bless-os). Doosre projects ke saath mat milao, warna aapke dusre users ka account bhi isme dikhega.
2. Supabase mein SQL Editor kholo, supabase-setup.sql ka poora text paste karo aur Run dabao. "Success" aana chahiye.
3. Authentication > URL Configuration mein "Site URL" mein apna Vercel link daalo (jaise https://bless-os.vercel.app). Redirect URLs mein bhi wahi daalo.
4. Authentication > Providers > Email mein "Confirm email" ON rehne do.
5. Project Settings > API se "Project URL" aur "anon public" key copy karo.
6. GitHub par config.js kholo, dono jagah wo daalo. KABHI "service_role" key mat daalna. Commit karo. Vercel apne aap naya version bana dega.

## Aap kya dekh sakte ho (sirf security ke liye)
Supabase > Table Editor mein:
- login_events: kisne kab login/logout kiya, galat PIN
- failed_logins: galat login ki ginti
- reports: users ki bheji hui reports
- error_logs: app ke errors (sirf error ka message)
- devices: kaun sa device kab online tha
Aap user ke notes, camera ya awaaz nahi dekh sakte, kyunki wo kabhi server par aate hi nahi.

## Galat istemal ho to
1. reports table mein report dekho.
2. Account band karne ke liye: Table Editor > profiles > us user ki row mein locked ko true karo. Wo 20 second ke andar sign out ho jayega aur dobara login nahi kar payega.

## Security ka kya hota hai
- 5 galat password: us email par 15 minute ke liye login band.
- 5 galat PIN: seedha sign out, dobara password lagana padega.
- Device kho jaye: Settings > Security se Lock ya Data mitao. Device online hote hi 20 second mein asar hota hai. Offline device par ye tab tak nahi chalega jab tak wo internet na pakde.
- "Doosre sab devices se sign out" ek button se.

## Sachchi limits (dhyan rakho)
- Koi kisi ka email daal kar baar baar galat password dale to us email par 15 minute ke liye login rok sakta hai. Ye is tarike ki kamzori hai. Bade pe jaake CAPTCHA lagana hoga.
- Notes sirf user ke device par hain, isliye aap un par koi galat content dekh ya hata nahi sakte. Galat istemal rokne ke liye report, account band karna aur Terms of Use hi tareeke hain.
- Jis device par PIN lock hai wo sirf browser ke andar ka lock hai. Jo browser ka data khol sakta hai, wo notes dekh sakta hai.
- privacy.html mein apna email likho. Ye sirf shuruaati draft hai, legal salah nahi. Launch se pehle vakil se dikhwa lo. India ke DPDP Act 2023 ke niyam aap par lagu ho sakte hain.
