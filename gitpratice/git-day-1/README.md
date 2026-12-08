# Git Practice: Day 1

## Git kya hai?

Git ek version control system hai. Isse hum files mein hue changes track kar sakte hain, purane versions dekh sakte hain aur team ke saath code par kaam kar sakte hain.

## Git install karna (Fedora / RHEL)

```bash
sudo dnf install git -y
Git install hua ya nahi check karna
git --version
Agar version number dikhe, jaise git version 2.x.x, toh Git install hai.
Git repository initialize karna
Project folder ke andar jaakar:
git init
git init current folder ko Git repository banata hai. Isse .git naam ka hidden folder banta hai.
Repository ka status dekhna
git status
Isse pata chalta hai ki kaunsi files nayi hain ya badli hain, aur kaunsi files commit ke liye ready hain.
File ko staging area mein add karna
git add README.md
Saari changed files stage karne ke liye:
git add .
Changes commit karna
git commit -m "Add Git basics notes"
Commit project ke changes ka saved snapshot hota hai.
Commits dekhna
git log --oneline
