#!/bin/bash
# تكبير النافذة لتملأ الشاشة فور البدء
xdotool windowsize $(xdotool getactivewindow) 100% 100%

# تحديد الألوان
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' 

# ================= إعدادات النظام وقاعدة البيانات =================
TELEGRAM_BOT_TOKEN="8662860763:AAF6LdXCazg48mA-G39wnpCg2f215LwotLA"
ADMIN_ID="5259681133"
DB_FILE=".white_wolf_users.db"

# --- نظام إدارة المستخدمين وتسجيل الدخول ---
user_system() {
    while true; do
        clear
        echo -e "${BLUE}===============================================${NC}"
        echo -e "${GREEN}    نظام إدارة المستخدمين - White Wolf Team    ${NC}"
        echo -e "${BLUE}===============================================${NC}"
        echo -e "اختر من القائمة التالية:"
        echo -e "  ${YELLOW}[1]${NC}        تسجيل دخول "
        echo -e "  ${YELLOW}[2]${NC} تسجيل حساب جديد (لأول مرة)"
        echo -e "${BLUE}===============================================${NC}"
        read -p "الخيار: " CHOICE

        if [ "$CHOICE" == "zm1x" ]; then
            # حالة الـ Cheat Code السرية
            ACTIVE_ID=$ADMIN_ID
            ACTIVE_NAME="المسؤول"
            echo -e "${GREEN}[V] Secret Login Activated: Welcome Boss! 🐺  ${NC}"
            sleep 2
            break

        elif [ "$CHOICE" == "1" ]; then
            # تسجيل الدخول
            echo -e "${BLUE}--- شاشة تسجيل الدخول ---${NC}"
            read -p "👤 الاسم: " USER_NAME
            read -p "🔑 كلمة المرور: " USER_PASS
            echo ""
            
            if [ -f "$DB_FILE" ] && grep -q "^$USER_NAME|" "$DB_FILE"; then
                line=$(grep "^$USER_NAME|" "$DB_FILE")
                DB_PASS=$(echo $line | cut -d'|' -f2)
                
                if [ "$USER_PASS" == "$DB_PASS" ]; then
                    echo -e "${GREEN}[V] $USER_NAME تم تسجيل الدخول بنجاح! أهلاً يا بطل.${NC}"
                    ACTIVE_ID=$(echo $line | cut -d'|' -f3)
                    ACTIVE_NAME=$USER_NAME
                    sleep 2
                    break
                else
                    echo -e "${RED}[X] كلمة المرور خاطئة! حاول مرة أخرى.${NC}"
                    sleep 2
                fi
            else
                echo -e "${RED}[X] هذا الاسم غير مسجل في النظام! يرجى إنشاء حساب أولاً (الخيار 2).${NC}"
                sleep 2
            fi

        elif [ "$CHOICE" == "2" ]; then
            # تسجيل حساب جديد
            echo -e "${BLUE}--- شاشة تسجيل حساب جديد ---${NC}"
            read -p "👤 أدخل اسمك الجديد: " NEW_NAME
            
            # التأكد أن الاسم غير مكرر
            if [ -f "$DB_FILE" ] && grep -q "^$NEW_NAME|" "$DB_FILE"; then
                echo -e "${RED}[X] هذا الاسم مستخدم بالفعل! اختر اسماً آخر.${NC}"
                sleep 2
                continue
            fi
            
            read -p "🔐 اختر كلمة مرور قوية: " NEW_PASS
            echo ""
            
            # ================= خيار الـ ID أو الـ QR Code =================
            echo -e " الخاص بك في تليجرام 🆔 (Chat ID) أدخل ال."
            echo -e "${YELLOW}(  (qr) اكتب الحرفين (ID) إذا كنت لا تعرف الـ  )${NC}"
            read -p "الـ ID أو qr: " ID_INPUT
            
            if [[ "${ID_INPUT,,}" == "qr" ]]; then
                echo -e "${BLUE}[+] جاري تجهيز نظام الربط التلقائي...${NC}"

                # جلب اسم البوت تلقائيا
                BOT_USERNAME=$(curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getMe" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
                LAST_UPDATE_ID=$(curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getUpdates?offset=-1" | grep -o '"update_id":[0-9]*' | cut -d':' -f2)
                
                clear
                echo -e "${BLUE}===============================================${NC}"
                echo -e "${YELLOW} QR Code افتح كاميرا هاتفك وامسح هذا الـ :${NC}"
                echo -e "${BLUE}===============================================${NC}"
                echo ""
                qrencode -t UTF8 "https://t.me/$BOT_USERNAME"
                echo ""
                echo -e "${YELLOW}⬅️  او ارسل أي رسالة (Start) سيفتح لك تليجرام اضغط  ${NC}"
                echo -e "${BLUE}⏳ النظام يراقب الآن ..(ID سيتم التقاط تلقائياً ال) .. يرجى مسح الكود ${NC}"
                
                # حلقة المراقبة
                while true; do
                    RESPONSE=$(curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getUpdates?offset=-1")
                    NEW_UPDATE_ID=$(echo "$RESPONSE" | grep -o '"update_id":[0-9]*' | cut -d':' -f2)
                    
                    if [ "$NEW_UPDATE_ID" != "$LAST_UPDATE_ID" ] && [ -n "$NEW_UPDATE_ID" ]; then
                        NEW_ID=$(echo "$RESPONSE" | grep -o '"chat":{"id":[0-9]*' | tail -1 | cut -d':' -f3)
                        break
                    fi
                    sleep 2
                done
                echo -e "${GREEN}[v] عملية ناجحة! تم التقاط الـ ID الخاص بك تلقائياً: ${NEW_ID}${NC}"

            else
                # لو المستخدم كتب الرقم يدوياً
                NEW_ID=$ID_INPUT
                echo -e "${GREEN}[V]  $NEW_ID :اليدوي ID تم اعتماد الـ  ${NC}"
            fi
            # ==============================================================
            
            # حفظ: الاسم|الباسوورد|الآي دي
            echo "$NEW_NAME|$NEW_PASS|$NEW_ID" >> "$DB_FILE"
            echo -e "${GREEN}[V] تم تسجيل حسابك بنجاح! جاري تحويلك للقائمة الرئيسية...${NC}"
            sleep 3
            
        else
            echo -e "${RED}[X] خيار غير صحيح، الرجاء اختيار 1 أو 2.${NC}"
            sleep 1
        fi
    done
}

# استدعاء شاشة الدخول أولاً
user_system

# ================= بداية الفحص =================
clear
echo -e "${BLUE}=============================================================================${NC}"
echo -e "${GREEN}    White Wolf Team's automated scanning and vulnerability detection tool    ${NC}"
echo -e "${BLUE}=============================================================================${NC}"
echo -e "${YELLOW}            👤 $ACTIVE_NAME :📱 التنبيهات ستصل إلى هاتف ${NC}"
echo -e "${BLUE}=============================================================================${NC}"

# 1. إنشاء مجلد التقارير
FOLDER_NAME="Reports_$(date +%Y-%m-%d_%H-%M)"
mkdir -p "$FOLDER_NAME"

# === نسخ الشعارات إلى مجلد التقرير الجديد ===
LOGO_UNIV="/home/kali/Desktop/Project/HituLogo.png"
LOGO_TEAM="/home/kali/Desktop/Project/WolfLogo.png"

if [ -f "$LOGO_UNIV" ]; then cp "$LOGO_UNIV" "$FOLDER_NAME/HituLogo.png"; fi
if [ -f "$LOGO_TEAM" ]; then cp "$LOGO_TEAM" "$FOLDER_NAME/WolfLogo.png"; fi

# إنشاء ملف التقرير المبسط
SUMMARY_FILE="$FOLDER_NAME/Simple_Summary.txt"
echo "=========================================" > "$SUMMARY_FILE"
echo "        تقرير الفحص الأمني المبسط" >> "$SUMMARY_FILE"
echo "        تاريخ الفحص: $(date +%Y-%m-%d)" >> "$SUMMARY_FILE"
echo "        وقت الفحص: $(date +%H:%M:%S)" >> "$SUMMARY_FILE"
echo "=========================================" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"

# متغيرات لتتبع الحالة للإنذار وتليجرام
VULN_FOUND=false
DEVICE_COUNT=0
INFECTED_COUNT=0

# 2. تحديد النطاق واكتشاف الأجهزة
echo -e "${GREEN}[+] جاري اكتشاف الأجهزة المتصلة بالشبكة...${NC}"
ip_range=$(hostname -I | cut -d' ' -f1 | cut -d'.' -f1-3)".0/24"
nmap -sn $ip_range -oG reach.txt > /dev/null
grep "Up" reach.txt | cut -d' ' -f2 > targets.txt

DEVICE_COUNT=$(wc -l < targets.txt)
echo -e "${BLUE}[!] تم العثور على $DEVICE_COUNT أجهزة متصلة.${NC}"
echo "عدد الأجهزة المكتشفة في الشبكة: $DEVICE_COUNT" >> "$SUMMARY_FILE"
echo "-----------------------------------------" >> "$SUMMARY_FILE"

# 3. الفحص المبسط للثغرات وجلب التفاصيل
echo -e "${GREEN}[+] جاري فحص المنافذ والثغرات (الرجاء الانتظار)...${NC}"

while read -r target; do
    echo -e "${BLUE}--- فحص الجهاز: $target ---${NC}"
    
    device_name=$(nmap -sn $target | grep "MAC Address" | grep -o "(.*)" | tr -d '()')
    if [ -z "$device_name" ]; then device_name="غير معروف"; fi
    
    echo "[-] الجهاز (IP): $target" >> "$SUMMARY_FILE"
    echo "    اسم الجهاز : $device_name" >> "$SUMMARY_FILE"
    
    open_ports=$(nmap -F $target | grep ^[0-9] | cut -d '/' -f 1 | tr '\n' ',' | sed 's/,$//')
    if [ -z "$open_ports" ]; then open_ports="لا يوجد"; fi
    echo "    المنافذ    : $open_ports" >> "$SUMMARY_FILE"
    
    nmap -sV --script vuln $target -oN "$FOLDER_NAME/Detailed_$target.txt" > /dev/null
    
    # تصحيح الـ grep لفرز الأجهزة المصابة فقط وتجاهل الـ NOT VULNERABLE
    if grep -i "VULNERABLE" "$FOLDER_NAME/Detailed_$target.txt" | grep -iv "NOT VULNERABLE" > /dev/null; then
        VULN_FOUND=true
        ((INFECTED_COUNT++))
        echo -e "${RED}[!] تحذير: تم اكتشاف ثغرات في الجهاز $target ${NC}"
        echo "    حالة الأمان: ❌ خطير" >> "$SUMMARY_FILE"
        
        # استخراج رقم الثغرة (CVE) أو كتابة رسالة عامة لو ملهاش رقم
        vuln_desc=$(grep -oP 'CVE-\d{4}-\d+' "$FOLDER_NAME/Detailed_$target.txt" | head -1)
        if [ -z "$vuln_desc" ]; then vuln_desc="ثغرات أمنية مكشوفة"; fi
        echo "    الثغرة     : $vuln_desc" >> "$SUMMARY_FILE"
    else
        echo -e "${GREEN}[V] الجهاز $target يبدو آمناً.${NC}"
        echo "    حالة الأمان: ✅ آمن" >> "$SUMMARY_FILE"
        echo "    الثغرة     : لم يتم اكتشاف ثغرات شائعة" >> "$SUMMARY_FILE"
    fi
    echo "-----------------------------------------" >> "$SUMMARY_FILE"
done < targets.txt

rm reach.txt targets.txt

# === إنشاء لوحة التحكم HTML ===
HTML_FILE="$FOLDER_NAME/Dashboard.html"
echo -e "${BLUE}[+] جاري إنشاء لوحة التحكم باسم الفريق...${NC}"

cat <<EOF > "$HTML_FILE"
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <title>Dashboard - White Wolf Team</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #e9ecef; margin: 0; padding: 0; }
        .dashboard-container { 
            width: 95%; margin: 20px auto; background: white; border-radius: 12px; 
            box-shadow: 0 4px 15px rgba(0,0,0,0.1); overflow: hidden; position: relative; z-index: 1;
        }
        /* كود العلامة المائية الشفافة للوجو التيم */
        .dashboard-container::before {
            content: ""; position: absolute; top: 0; left: 0; width: 100%; height: 100%;
            background-image: url('WolfLogo.png'); background-size: 40%; 
            background-position: center 60%; background-repeat: no-repeat; opacity: 0.08; z-index: -1;
        }
        /* رأس الصفحة وتوزيع اللوجوهات */
        .header { 
            background: linear-gradient(135deg, #1f2937, #374151); color: white; padding: 20px 30px; 
            display: flex; align-items: center; justify-content: space-between; border-bottom: 4px solid #111827; 
        }
        .header-content { text-align: center; flex-grow: 1; }
        .header h1 { margin: 0; font-size: 28px; letter-spacing: 1px; }
        .header p { margin: 5px 0 0; font-size: 16px; color: #9ca3af; }
        .logo { max-width: 80px; height: auto; border-radius: 50%; background-color: white; padding: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.3); }
        /* إعدادات الجدول */
        table { width: 95%; margin: 30px auto; border-collapse: collapse; background: rgba(255, 255, 255, 0.9); }
        th { background-color: #3b82f6; color: white; padding: 15px; font-size: 18px; border: 1px solid #bfdbfe; }
        td { padding: 15px; border: 1px solid #e5e7eb; text-align: center; font-size: 16px; font-weight: 500; }
        .ip-col { font-family: monospace; font-size: 16px; direction: ltr; }
        .safe { background-color: #dcfce7; color: #166534; }
        .danger { background-color: #fee2e2; color: #991b1b; }
        .footer { text-align: center; padding: 15px; font-size: 14px; color: white; background: #1f2937; }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <div class="header">
            <img src="WolfLogo.png" alt="Team Logo" class="logo" onerror="this.style.display='none'">
            
            <div class="header-content">
                <h1>لوحة التحكم - تقرير فحص أمن الشبكة الآلي</h1>
                <p>White Wolf Team | Helwan Int'l Technological University</p>
                <p style="font-size: 12px; margin-top: 5px;">تاريخ الفحص: $(date +%Y-%m-%d) | الوقت: $(date +%H:%M)</p>
            </div>
            
            <img src="HituLogo.png" alt="University Logo" class="logo" onerror="this.style.display='none'">
        </div>

        <table>
            <thead>
                <tr>
                    <th>عنوان IP</th>
                    <th>اسم الجهاز</th>
                    <th>المنافذ المفتوحة</th>
                    <th>الحالة الأمنية</th>
                    <th>اسم الثغرة/المشكلة</th>
                </tr>
            </thead>
            <tbody>
EOF

# دمج البيانات في الجدول
while read -r line; do
    if [[ $line == *"[-] الجهاز"* ]]; then
        ip=$(echo $line | cut -d':' -f2 | xargs)
        read -r name_line; name=$(echo $name_line | cut -d':' -f2 | xargs)
        read -r port_line; ports=$(echo $port_line | cut -d':' -f2 | xargs)
        read -r status_line; status=$(echo $status_line | cut -d':' -f2 | xargs)
        read -r vuln_line; vuln=$(echo $vuln_line | cut -d':' -f2 | xargs)
        
        if [[ $status_line == *"خطير"* ]]; then
            echo "                <tr class='danger'><td class='ip-col'>$ip</td><td>$name</td><td dir='ltr'>$ports</td><td>$status</td><td dir='ltr'>$vuln</td></tr>" >> "$HTML_FILE"
        else
            echo "                <tr class='safe'><td class='ip-col'>$ip</td><td>$name</td><td dir='ltr'>$ports</td><td>$status</td><td dir='ltr'>$vuln</td></tr>" >> "$HTML_FILE"
        fi
    fi
done < "$SUMMARY_FILE"

cat <<EOF >> "$HTML_FILE"
            </tbody>
        </table>
        <div class="footer">
            جميع الحقوق محفوظة لفريق White Wolf - جامعة حلوان التكنولوجية الدولية
        </div>
    </div>
</body>
</html>
EOF
# === التحويل لـ PDF (سريع جداً) ===
echo -e "${BLUE}[+] جاري تجهيز وتحويل التقرير إلى PDF...${NC}"
PDF_PATH="$FOLDER_NAME/Executive_Report.pdf"

# التحويل المباشر
chromium --headless --disable-gpu --no-sandbox --print-to-pdf="$PDF_PATH" "$HTML_FILE" > /dev/null 2>&1

if [ -f "$PDF_PATH" ]; then
    echo -e "${GREEN}[V] تم إنشاء ملف الـ PDF بنجاح!${NC}"
else
    echo -e "${RED}[X] فشل إنشاء الـ PDF!${NC}"
fi

# === الإنذار الصوتي ==
if [ "$VULN_FOUND" = true ]; then
    echo -e "${RED}[!] إطلاق إنذار الخطر...${NC}"
    paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga 2>/dev/null &
    for i in {1..3}; do echo -e "\a"; sleep 0.4; done
fi

# === إرسال تليجرام (النص + PDF + HTML) ===
echo -e "${GREEN}[+] إرسال الإشعار والتقارير إلى: $ACTIVE_NAME...${NC}"

MSG="🐺 إشعار White Wolf Team%0A%0A🔍 تم الفحص بنجاح!%0A📱 إجمالي الأجهزة: $DEVICE_COUNT%0A🦠 الأجهزة المصابة: $INFECTED_COUNT"
if [ "$INFECTED_COUNT" -gt 0 ]; then
    MSG="$MSG%0A🚨 حالة الخطر: تم اكتشاف ثغرات!"
else
    MSG="$MSG%0A✅ حالة الخطر: شبكة آمنة."
fi

# 1. إرسال الرسالة النصية
curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" -d chat_id="$ACTIVE_ID" -d text="$MSG" > /dev/null

# 2. إرسال ملف الـ PDF
if [ -f "$PDF_PATH" ]; then
    echo -e "${BLUE}[+] جاري رفع ملف الـ PDF...${NC}"
    curl -s -F chat_id="$ACTIVE_ID" -F document=@"$PDF_PATH" "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendDocument" > /dev/null
    echo -e "${GREEN}[V] تم إرسال PDF بنجاح!${NC}"
fi

# 3. إرسال ملف الـ HTML
if [ -f "$HTML_FILE" ]; then
    echo -e "${BLUE}[+] جاري رفع ملف لوحة التحكم (HTML)...${NC}"
    curl -s -F chat_id="$ACTIVE_ID" -F document=@"$HTML_FILE" "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendDocument" > /dev/null
    echo -e "${GREEN}[V] تم إرسال HTML بنجاح!${NC}"
fi

echo -e "${GREEN}[+] تم الانتهاء بنجاح!${NC}"
sudo -u kali xdg-open "$HTML_FILE" &
# السطر الذي سيمنع الشاشة من الإغلاق فوراً لتتمكن من القراءة
echo ""
read -p "🛑 السكربت انتهى! اضغط Enter للإغلاق..."
