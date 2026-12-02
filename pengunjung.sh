#!/bin/bash

FILE_ANTRIAN="data_antrian.txt"
FILE_COUNTER="nomor_terakhir.txt"
FILE_PANGGILAN="sedang_dipanggil.txt"

touch "$FILE_ANTRIAN" "$FILE_PANGGILAN"
if [ ! -f "$FILE_COUNTER" ]; then
    echo "0" > "$FILE_COUNTER"
fi

daftar_tunggu() {
    echo "=================================================="
    echo "                 DAFTAR TUNGGU                    "
    echo "=================================================="

    if [ -s "$FILE_PANGGILAN" ]; then
        echo "Sedang Dilayani / Terakhir Dipanggil:"
        tail -n 3 "$FILE_PANGGILAN" | nl -w2 -s". "
        echo "--------------------------------------------------"
    fi

    echo "Menunggu Giliran:"
    if [ ! -s "$FILE_ANTRIAN" ]; then
        echo "(Tidak ada pengunjung dalam daftar tunggu)"
    else
        awk -F' [|] ' '{printf "%2d. %-5s | %-20s | Daftar: %s\n", NR, $1, $2, $3}' "$FILE_ANTRIAN"
    fi

    total=$(wc -l < "$FILE_ANTRIAN")
    echo "--------------------------------------------------"
    echo "Jumlah dalam daftar tunggu: $total orang"
}

ambil_antrian() {
    read -p "Masukkan nama pengunjung: " nama
    if [ -z "$nama" ]; then
        echo "Error: nama tidak boleh kosong!"
        return
    fi

    nomor=$(cat "$FILE_COUNTER")
    nomor=$((nomor + 1))
    echo "$nomor" > "$FILE_COUNTER"

    kode=$(printf "A%03d" "$nomor")
    waktu=$(date +"%H:%M:%S")

    echo "$kode | $nama | $waktu" >> "$FILE_ANTRIAN"
    echo "--------------------------------------------------"
    echo "Nomor Antrian Anda : $kode"
    echo "Nama               : $nama"
    echo "Waktu Daftar       : $waktu"
    echo "--------------------------------------------------"
}

cek_posisi_antrian() {
    read -p "Masukkan kode antrian (contoh A001) atau nama: " cari
    if [ -z "$cari" ]; then
        echo "Error: input pencarian tidak boleh kosong!"
        return
    fi

    hasil=$(grep -n -i "$cari" "$FILE_ANTRIAN")
    if [ -z "$hasil" ]; then
        echo "Data '$cari' tidak ditemukan di daftar tunggu (mungkin sudah dipanggil atau belum terdaftar)."
    else
        echo "--------------------------------------------------"
        while IFS= read -r baris; do
            posisi=$(echo "$baris" | cut -d: -f1)
            detail=$(echo "$baris" | cut -d: -f2-)
            orang_di_depan=$((posisi - 1))
            echo "Posisi ke-$posisi di daftar tunggu ($orang_di_depan orang di depan)"
            echo "Detail: $detail"
            echo "--------------------------------------------------"
        done <<< "$hasil"
    fi
}

while true; do
    clear
    echo ""
    echo "=================================================="
    echo "                 MENU PENGUNJUNG                  "
    echo "=================================================="
    echo "1. Ambil Nomor Antrian"
    echo "2. Lihat Daftar Tunggu"
    echo "3. Cek Posisi Antrian Saya"
    echo "4. Keluar"
    echo "--------------------------------------------------"
    read -p "Pilih menu [1-4]: " pilih_pengunjung
    echo ""

    case $pilih_pengunjung in
        1) ambil_antrian ;;
        2) daftar_tunggu ;;
        3) cek_posisi_antrian ;;
        4) echo "Terima kasih telah berkunjung!"; exit 0 ;;
        *) echo "Pilihan tidak valid, silakan masukkan angka 1-4." ;;
    esac

    echo ""
    read -p "Tekan [enter] untuk kembali ke menu..."
done