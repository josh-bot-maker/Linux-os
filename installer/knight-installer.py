#!/usr/bin/env python3
import tkinter as tk, subprocess, json, os, threading, urllib.request
from tkinter import ttk

BG, GOLD = "#1a1a2e", "#e8c547"
root = tk.Tk(); root.title("Installer KnightOS")
root.geometry("720x480"); root.configure(bg=BG)
choix = {}

def ecran(f):
    for w in root.winfo_children(): w.destroy()
    f(); root.update_idletasks()

def titre(t, s=""):
    tk.Label(root, text=t, font=("Sans",24,"bold"), fg=GOLD, bg=BG).pack(pady=(40,8))
    if s: tk.Label(root, text=s, font=("Sans",12), fg="white", bg=BG).pack(pady=5)

def bouton(t, cmd, bas=True):
    b = tk.Button(root, text=t, font=("Sans",13,"bold"), bg=GOLD, fg=BG,
                  padx=30, pady=8, command=cmd)
    b.pack(side="bottom", pady=35) if bas else b.pack(pady=10)
    return b

def disques():
    try:
        out = subprocess.check_output(
            ["lsblk","-J","-d","-o","NAME,SIZE,MODEL,TYPE"], text=True)
        return [d for d in json.loads(out)["blockdevices"]
                if d["type"]=="disk" and not d["name"].startswith("loop")]
    except Exception:
        return []

def bienvenue():
    titre("⚔ KnightOS", "Bienvenue ! Cet assistant va installer KnightOS\nsur votre ordinateur, en quelques clics.")
    tk.Label(root, text="Disposition du clavier :", fg="white", bg=BG).pack(pady=(30,5))
    kb = ttk.Combobox(root, values=["Français (AZERTY)","Anglais (QWERTY)"],
                      state="readonly", width=30); kb.current(0); kb.pack()
    def appliquer_kb(e=None):
        choix["kb"] = "fr" if kb.current()==0 else "us"
        subprocess.Popen(["setxkbmap", choix["kb"]])
    kb.bind("<<ComboboxSelected>>", appliquer_kb); appliquer_kb()
    tzlabel = tk.Label(root, text="Fuseau horaire : detection...", fg="white", bg=BG)
    tzlabel.pack(pady=(15,0))
    def detecter_tz():
        tz = "Africa/Douala"
        try:
            tz = urllib.request.urlopen("https://ipapi.co/timezone/", timeout=5).read().decode().strip() or tz
        except Exception: pass
        choix["tz"] = tz
        root.after(0, lambda: tzlabel.config(text="Fuseau horaire : "+tz+" (automatique)"))
    threading.Thread(target=detecter_tz, daemon=True).start()
    tk.Label(root, text="Testez votre clavier ici :", fg="white", bg=BG).pack(pady=(10,0))
    tk.Entry(root, width=34).pack(pady=5)
    bouton("Commencer →", lambda: ecran(choix_disque))

def choix_disque():
    titre("Où installer KnightOS ?",
          "Choisissez le disque. Tout son contenu sera effacé\nà l'étape de confirmation, pas avant.")
    liste = disques()
    var = tk.StringVar()
    if not liste:
        tk.Label(root, text="Aucun disque détecté.", fg="red", bg=BG).pack(pady=20)
    for d in liste:
        nom = f"Disque {d['size']}  {d.get('model') or ''}  (/dev/{d['name']})"
        tk.Radiobutton(root, text=nom, variable=var, value=d["name"],
                       font=("Sans",12), fg="white", bg=BG,
                       selectcolor=BG, activebackground=BG).pack(anchor="w", padx=140, pady=6)
    def suite():
        if var.get():
            choix["disque"] = "/dev/" + var.get()
            print("Disque choisi :", choix["disque"])
            ecran(avertissement)
    b=bouton("Suivant", suite)
    if not liste: b.config(state="disabled")
    tk.Button(root, text="← Retour", command=lambda: ecran(bienvenue)).place(x=20, y=430)

def avertissement():
    titre("⚠ Attention", f"Le disque {choix.get('disque','')} va être entièrement effacé.\n"
          "Vos fichiers, photos et documents dessus seront perdus.")
    ok = tk.BooleanVar()
    tk.Checkbutton(root, text="Je comprends, ce disque peut être effacé",
                   variable=ok, fg="white", bg=BG, selectcolor=BG,
                   activebackground=BG,
                   command=lambda: btn.config(state="normal" if ok.get() else "disabled")
                   ).pack(pady=25)
    btn = bouton("Continuer →", lambda: ecran(utilisateur))
    btn.config(state="disabled")
    tk.Button(root, text="← Retour", command=lambda: ecran(choix_disque)).place(x=20, y=430)

def champ(label, secret=False):
    tk.Label(root, text=label, fg="white", bg=BG).pack(pady=(12,3))
    e = tk.Entry(root, width=34, show="*" if secret else "")
    e.pack(); return e

def utilisateur():
    titre("Votre compte", "Ce sera votre nom pour ouvrir KnightOS.")
    nom = champ("Votre nom :")
    user = champ("Nom d'utilisateur (sans espace) :")
    mdp1 = champ("Mot de passe :", True)
    mdp2 = champ("Mot de passe encore une fois :", True)
    err = tk.Label(root, text="", fg="#ff6b6b", bg=BG); err.pack(pady=8)
    def suite():
        u = user.get().strip().lower()
        if not nom.get().strip() or not u.isalnum():
            err.config(text="Nom ou utilisateur invalide."); return
        if len(mdp1.get()) < 4:
            err.config(text="Mot de passe trop court, 4 caracteres minimum."); return
        if mdp1.get() != mdp2.get():
            err.config(text="Les deux mots de passe sont differents."); return
        choix.update(nom=nom.get().strip(), user=u, mdp=mdp1.get())
        ecran(resume)
    b=bouton("Suivant", suite)
    if not liste: b.config(state="disabled")
    tk.Button(root, text="\u2190 Retour", command=lambda: ecran(avertissement)).place(x=20, y=430)

def resume():
    titre("Pr\u00eat \u00e0 installer", f"Disque : {choix.get('disque','')}\n"
          f"Utilisateur : {choix.get('user','')} ({choix.get('nom','')})\n"
          "Bureau : JWM\n\nDerni\u00e8re v\u00e9rification avant le grand saut.")
    bouton("Installer KnightOS", lambda: ecran(installation))
    tk.Button(root, text="\u2190 Retour", command=lambda: ecran(utilisateur)).place(x=20, y=430)


def installation():
    titre("Installation en cours", "Ne pas \u00e9teindre l'ordinateur.")
    barre = ttk.Progressbar(root, length=480, maximum=4)
    barre.pack(pady=30)
    msg = tk.Label(root, text="D\u00e9marrage...", fg="white", bg=BG)
    msg.pack()
    def travail():
        env = dict(os.environ, KNIGHT_CONFIRM="1", DISK=choix.get("disque","/dev/sda"), KB=choix.get("kb","fr"), TZNAME=choix.get("tz","Africa/Douala"), KUSER=choix.get("user","knight"), KPASS=choix.get("mdp",""))
        ici = os.path.dirname(os.path.abspath(__file__))
        proc = subprocess.Popen(["/usr/bin/doas","/usr/bin/env"]+[k+"="+env[k] for k in ("KNIGHT_CONFIRM","DISK","KB","TZNAME","KUSER","KPASS")]+[os.path.join(ici,"backend.sh")],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, env=env)
        for ligne in proc.stdout:
            ligne = ligne.strip()
            if ligne.startswith("ETAPE"):
                n = int(ligne.split()[1].split("/")[0])
                root.after(0, lambda n=n, l=ligne: (barre.config(value=n),
                             msg.config(text=l.split(" ",2)[-1])))
            if ligne.startswith("TERMINE"):
                root.after(0, lambda: ecran(termine))
        proc.wait()
        if proc.returncode != 0:
            root.after(0, lambda: msg.config(text="Erreur, installation interrompue."))
    threading.Thread(target=travail, daemon=True).start()

def termine():
    titre("KnightOS est install\u00e9 !",
          "Retirez la cl\u00e9 USB, puis red\u00e9marrez.\n"
          f"Bonjour {choix.get('nom','')} !")
    bouton("Red\u00e9marrer", lambda: os.system("reboot"))


ecran(bienvenue)
root.mainloop()
