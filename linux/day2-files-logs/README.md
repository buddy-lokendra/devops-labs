cat > README.md <<'EOF'
# Linux Day 2: Files and Logs

## Aaj kya seekha?

Log file mein app ya system ke messages hote hain. Is practice mein `app.log` banayi aur usmein do messages rakhe:

- `INFO app started`
- `ERROR database timeout`

## Practice commands

File mein pehla message likhna:

    echo "INFO app started" > app.log

`>` file mein text likhta hai. File pehle se ho toh purana content replace ho jaata hai.

File ke aakhir mein message jodna:

    echo "ERROR database timeout" >> app.log

`>>` file ke aakhir mein naya text jodta hai.

Poora content dekhna:

    cat app.log

Pehli line dekhna:

    head -n 1 app.log

Aakhri line dekhna:

    tail -n 1 app.log

ERROR wali line dhoondhna:

    grep "ERROR" app.log

## Agli practice

- `less app.log` - file ko page-by-page padhna; band karne ke liye `q` dabao.
- `find . -name "*.log"` - current folder aur uske andar `.log` files dhoondhna.
EOF
