#!/bin/bash
# Sriyan Nodes Master Installer
set -e
cd /home/container

# Banner - clean and legible
clear
echo ""
echo "  _____ _____ _____ __     __       _   _  _____ _____ "
echo " / ____|  __ \\_   _|\\ \\   / /      | \\ | |/ ____|  __ \\"
echo "| (___ | |  | || |   \\ \\_/ /       |  \\| | |  __| |  | |"
echo " \\___ \\| |  | || |    \\   /   _    | . \` | | |_ | |  | |"
echo " ____) | |__| || |_    | |   | |___| |\\  | |__| | |__| |"
echo "|_____/|_____/_____|   |_|   |_____|_| \\_|\\_____|_____/ "
echo ""
echo "Welcome to Sriyan Nodes Master Installer 🚀"
echo "This installer downloads and configures your selected server/runtime."

# Function: Select Category
select_category() {
    echo "Choose a category:"
    echo "1) Minecraft"
    echo "2) Discord Bots"
    echo "3) Exit Installer"
    read -p "> " cat_choice
    case "$cat_choice" in
        1) category="minecraft"; select_minecraft ;;
        2) category="bots"; select_bots ;;
        3) echo "Exiting installer."; exit 0 ;;
        *) echo "Invalid choice"; select_category ;;
    esac
}

# Minecraft menu
select_minecraft() {
    echo "Choose server type:"
    echo "1) Paper"
    echo "2) Purpur"
    echo "3) Spigot (BuildTools)"
    echo "4) Forge"
    echo "5) Fabric"
    echo "6) BungeeCord"
    echo "7) Velocity"
    echo "8) Back"
    read -p "> " sub_choice
    case "$sub_choice" in
        1) mc_type="paper"; select_paper_version ;;
        2) mc_type="purpur"; select_purpur_version ;;
        3) mc_type="spigot"; spigot_instructions ;;
        4) mc_type="forge"; select_forge_version ;;
        5) mc_type="fabric"; select_fabric_version ;;
        6) mc_type="bungeecord"; select_bungee_version ;;
        7) mc_type="velocity"; select_velocity_version ;;
        8) select_category ;;
        *) echo "Invalid"; select_minecraft ;;
    esac
}

# Discord Bots menu
select_bots() {
    echo "Choose runtime:"
    echo "1) Node.js"
    echo "2) JavaScript (node)"
    echo "3) Python"
    echo "4) Java"
    echo "5) Go (Golang)"
    echo "6) Back"
    read -p "> " bot_choice
    case "$bot_choice" in
        1|2) bot_type="node"; install_node ;;
        3) bot_type="python"; install_python ;;
        4) bot_type="java"; install_java ;;
        5) bot_type="go"; install_go ;;
        6) select_category ;;
        *) echo "Invalid"; select_bots ;;
    esac
}

# PAPER installer
select_paper_version() {
    echo "Fetching Paper versions..."
    if command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        versions=$(curl -s https://api.papermc.io/v2/projects/paper | jq -r '.versions[]')
    fi
    if [ -z "$versions" ]; then
        read -p "Enter Minecraft version (e.g., 1.20.4): " paper_ver
    else
        echo "$versions"
        read -p "Type version to install: " paper_ver
    fi
    build=$(curl -s https://api.papermc.io/v2/projects/paper/versions/$paper_ver/builds | jq -r '.builds[-1]')
    url="https://api.papermc.io/v2/projects/paper/versions/$paper_ver/builds/$build/downloads/paper-$paper_ver-$build.jar"
    echo "Downloading $url"
    curl -L --fail -o server.jar "$url" || { echo "Download failed"; exit 1; }
    finalize_java_server
}

# Finalize Java server
finalize_java_server() {
    echo "eula=true" > eula.txt
    cat > run.sh <<'RUNSH'
#!/bin/bash
cd /home/container
java -Xms128M -Xmx${SERVER_MEMORY:-1024M} -jar server.jar nogui
RUNSH
    chmod +x run.sh
    echo "Installation complete. Starting server..."
    bash run.sh
}

# Node.js installer
install_node() {
    echo "Node.js runtime selected."
    if [ -f package.json ]; then npm install --production; fi
    cat > run.sh <<'RUNNODE'
#!/bin/bash
cd /home/container
if [ -f index.js ]; then node index.js
elif [ -f bot.js ]; then node bot.js
else echo "No index.js/bot.js found."; tail -f /dev/null
fi
RUNNODE
    chmod +x run.sh
    bash run.sh
}

# Python installer
install_python() {
    echo "Python runtime selected."
    if [ -f requirements.txt ]; then pip3 install -r requirements.txt; fi
    cat > run.sh <<'RUNPY'
#!/bin/bash
cd /home/container
if [ -f bot.py ]; then python3 bot.py
else echo "No bot.py found."; tail -f /dev/null
fi
RUNPY
    chmod +x run.sh
    bash run.sh
}

# Start installer
select_category
