#!/usr/bin/env bash

# 定义颜色变量
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
NC='\033[0m'

# ------------------ Root 权限强制检测 ------------------
if [ "$(id -u)" != "0" ]; then
    echo -e "${RED}❌ 错误：未获取到 Root 权限！${NC}"
    echo -e "${RED}请在终端输入 su 回车后，再运行此脚本。${NC}"
    exit 1
fi

# ------------------ 固定路径 ------------------
APP_CONFIG_PATH="/data/user/0/app.caesar.launcher/files/caesar/runtime/data/work/Config"
MODULE_CONFIG_PATH="/data/adb/caesar_launcher/work/Config"

# ------------------ 配置区 ------------------
dec() { echo "$1" | base64 -d; }

URL1=$(dec "aHR0cHM6Ly9yYXcuZ2l0bWlycm9yLmNvbS9jaGVuYmVpeHVhbjY2Ni9DYWVzYXIvbWFpbi9Db25maWcuemlw")
URL2=$(dec "aHR0cHM6Ly9jZG4uanNkZWxpdnIubmV0L2doL2NoZW5iZWl4dWFuNjY2L0NhZXNhckBtYWluL0NvbmZpZy56aXA=")
URL3=$(dec "aHR0cHM6Ly9naXRodWJwcm94eS5jYy9odHRwczovL3Jhdy5naXRodWJ1c2VyY29udGVudC5jb20vY2hlbmJlaXh1YW42NjYvQ2Flc2FyL21haW4vQ29uZmlnLnppcA==")

APK_URL1=$(dec "aHR0cHM6Ly9yYXcuZ2l0bWlycm9yLmNvbS9jaGVuYmVpeHVhbjY2Ni9DYWVzYXIvbWFpbi9iYXNlLmFwaw==")
APK_URL2=$(dec "aHR0cHM6Ly9jZG4uanNkZWxpdnIubmV0L2doL2NoZW5iZWl4dWFuNjY2L0NhZXNhckBtYWluL2Jhc2UuYXBr")
APK_URL3=$(dec "aHR0cHM6Ly9naXRodWJwcm94eS5jYy9odHRwczovL3Jhdy5naXRodWJ1c2VyY29udGVudC5jb20vY2hlbmJlaXh1YW42NjYvQ2Flc2FyL21haW4vYmFzZS5hcGs=")

MOD_URL1="https://raw.gitmirror.com/chenbeixuan666/Caesar/main/Caesar%E6%A8%A1%E5%9D%97.zip"
MOD_URL2="https://cdn.jsdelivr.net/gh/chenbeixuan666/Caesar@main/Caesar%E6%A8%A1%E5%9D%97.zip"
MOD_URL3="https://githubproxy.cc/https://raw.githubusercontent.com/chenbeixuan666/Caesar/main/Caesar%E6%A8%A1%E5%9D%97.zip"

APP_ZIP_FILE="Config.zip"
MODULE_ZIP_FILE="Config.zip"
APK_FILE="base.apk"
MOD_FILE="Caesar模块.zip" 

SHOP_URL=$(dec "aHR0cHM6Ly93d3cuODIwZmFrYS5jbi8vbGlua3MvQjA0RTI2OUI=")

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_EXISTS=false
MODULE_EXISTS=false

# ------------------ 工具函数 ------------------
to_abs() {
    case "$1" in
        /*) echo "$1" ;;
        *)  echo "$SCRIPT_DIR/$1" ;;
    esac
}

extract_zip() {
    local zip_input="$1" target="$2"
    local zipfile

    if [ -z "$zip_input" ]; then return 1; fi
    zipfile="$(to_abs "$zip_input")"
    if [ ! -f "$zipfile" ]; then return 1; fi

    command -v unzip >/dev/null 2>&1 || return 1

    local tmp_extract
    tmp_extract="$(mktemp -d)"
    
    unzip -o "$zipfile" -d "$tmp_extract" > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        rm -rf "$tmp_extract"
        return 1
    fi

    local source_dir="$tmp_extract"
    local item_count=$(ls -A "$tmp_extract" | wc -l)
    local first_item=$(ls -A "$tmp_extract" | head -n 1)

    if [ "$item_count" -eq 1 ] && [ -d "$tmp_extract/$first_item" ]; then
        source_dir="$tmp_extract/$first_item"
    fi

    cp -a "$source_dir/." "$target/"
    local ret=$?
    rm -rf "$tmp_extract"
    
    return $ret
}

# ------------------ 下载逻辑 ------------------
auto_download() {
    local dl_cmd=""
    if command -v curl >/dev/null 2>&1; then dl_cmd="curl"; elif command -v wget >/dev/null 2>&1; then dl_cmd="wget"; fi

    if [ ! -s "$SCRIPT_DIR/$APP_ZIP_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$APP_ZIP_FILE" 2>/dev/null || echo 0) -le 1000 ]; then
        rm -f "$SCRIPT_DIR/$APP_ZIP_FILE"
        if [ "$dl_cmd" = "curl" ]; then 
            curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL1" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL2" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL3"
        else 
            wget -q -T 5 -O "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL1" || wget -q -T 5 -O "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL2" || wget -q -T 5 -O "$SCRIPT_DIR/$APP_ZIP_FILE" "$URL3"
        fi
        if [ ! -s "$SCRIPT_DIR/$APP_ZIP_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$APP_ZIP_FILE" 2>/dev/null || echo 0) -le 1000 ]; then rm -f "$SCRIPT_DIR/$APP_ZIP_FILE"; fi
    fi

    if [ ! -s "$SCRIPT_DIR/$APK_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$APK_FILE" 2>/dev/null || echo 0) -le 1000 ]; then
        rm -f "$SCRIPT_DIR/$APK_FILE"
        if [ "$dl_cmd" = "curl" ]; then 
            curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APK_FILE" "$APK_URL1" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APK_FILE" "$APK_URL2" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$APK_FILE" "$APK_URL3"
        else 
            wget -q -T 5 -O "$SCRIPT_DIR/$APK_FILE" "$APK_URL1" || wget -q -T 5 -O "$SCRIPT_DIR/$APK_FILE" "$APK_URL2" || wget -q -T 5 -O "$SCRIPT_DIR/$APK_FILE" "$APK_URL3"
        fi
        if [ ! -s "$SCRIPT_DIR/$APK_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$APK_FILE" 2>/dev/null || echo 0) -le 1000 ]; then rm -f "$SCRIPT_DIR/$APK_FILE"; fi
    fi

    if [ ! -s "$SCRIPT_DIR/$MOD_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$MOD_FILE" 2>/dev/null || echo 0) -le 1000 ]; then
        rm -f "$SCRIPT_DIR/$MOD_FILE"
        if [ "$dl_cmd" = "curl" ]; then 
            curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL1" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL2" || curl -s -L --connect-timeout 5 -o "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL3"
        else 
            wget -q -T 5 -O "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL1" || wget -q -T 5 -O "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL2" || wget -q -T 5 -O "$SCRIPT_DIR/$MOD_FILE" "$MOD_URL3"
        fi
        if [ ! -s "$SCRIPT_DIR/$MOD_FILE" ] || [ $(stat -c %s "$SCRIPT_DIR/$MOD_FILE" 2>/dev/null || echo 0) -le 1000 ]; then rm -f "$SCRIPT_DIR/$MOD_FILE"; fi
    fi
}

# ------------------ 核心功能函数 ------------------
detect_paths() {
    APP_EXISTS=false
    MODULE_EXISTS=false
    [ -d "$APP_CONFIG_PATH" ] && APP_EXISTS=true
    [ -d "$MODULE_CONFIG_PATH" ] && MODULE_EXISTS=true
}

install_module() {
    if [ ! -f "$SCRIPT_DIR/$MOD_FILE" ]; then
        echo -e "${RED}❌ 模块刷入失败（未找到模块文件）${NC}"
        return
    fi

    local INSTALL_OK=1
    local IS_SUPPORTED=false

    if command -v ksud >/dev/null 2>&1 || [ -f "/data/adb/ksu/bin/ksud" ]; then
        IS_SUPPORTED=true
        if command -v ksud >/dev/null 2>&1; then
            su -c "ksud module install '$SCRIPT_DIR/$MOD_FILE'" >/dev/null 2>&1
        else
            su -c "/data/adb/ksu/bin/ksud module install '$SCRIPT_DIR/$MOD_FILE'" >/dev/null 2>&1
        fi
        INSTALL_OK=$?
    elif [ -d "/data/adb/zygisksu" ] || [ -d "/data/adb/zako" ] || [ -f "/data/adb/modules/zygisksu/module.prop" ]; then
        IS_SUPPORTED=true
        if [ -f "/data/adb/ksu/bin/ksud" ]; then
            su -c "/data/adb/ksu/bin/ksud module install '$SCRIPT_DIR/$MOD_FILE'" >/dev/null 2>&1
            INSTALL_OK=$?
        else
            su -c "magisk --install-module '$SCRIPT_DIR/$MOD_FILE'" >/dev/null 2>&1
            INSTALL_OK=$?
        fi
    fi

    if [ "$IS_SUPPORTED" = false ]; then
        echo -e "${RED}❌ 模块刷入失败（该模块只能适用于 KSU 跟杂鱼面具）${NC}"
        return
    fi

    if [ "$INSTALL_OK" -eq 0 ]; then
        echo -e "${GREEN}✅ 模块刷入成功${NC}"
        echo -e "${YELLOW}是否需要立即重启设备？(y/n)${NC}"
        read reboot_choice
        if [ "$reboot_choice" = "y" ] || [ "$reboot_choice" = "Y" ]; then
            su -c "reboot"
        fi
    else
        echo -e "${RED}❌ 模块刷入失败${NC}"
    fi
}

install_apk() {
    if [ ! -f "$SCRIPT_DIR/$APK_FILE" ]; then
        echo -e "${RED}❌ APP安装失败（未找到安装包）${NC}"
        return
    fi
    local tmp_apk="/data/local/tmp/caesar_install.apk"
    su -c "cp -f '$SCRIPT_DIR/$APK_FILE' '$tmp_apk' && chmod 644 '$tmp_apk' && pm install -r '$tmp_apk'" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ APP安装成功${NC}"
    else
        echo -e "${RED}❌ APP安装失败${NC}"
    fi
    su -c "rm -f '$tmp_apk'" > /dev/null 2>&1
}

backup_config() {
    detect_paths
    local backup_done=false
    local backup_fail=false
    if [ "$APP_EXISTS" = true ]; then
        local app_parent=$(dirname "$APP_CONFIG_PATH")
        local app_dirname=$(basename "$APP_CONFIG_PATH")
        su -c "cd '$app_parent' && tar -czf 'Config_backup.tar.gz' '$app_dirname'" >/dev/null 2>&1
        if [ $? -eq 0 ]; then backup_done=true; else backup_fail=true; fi
    fi
    if [ "$MODULE_EXISTS" = true ]; then
        local mod_parent=$(dirname "$MODULE_CONFIG_PATH")
        local mod_dirname=$(basename "$MODULE_CONFIG_PATH")
        su -c "cd '$mod_parent' && tar -czf 'Config_backup.tar.gz' '$mod_dirname'" >/dev/null 2>&1
        if [ $? -eq 0 ]; then backup_done=true; else backup_fail=true; fi
    fi
    
    if [ "$backup_done" = true ] && [ "$backup_fail" = false ]; then
        echo -e "${GREEN}✅ 备份成功${NC}"
    elif [ "$backup_done" = true ] && [ "$backup_fail" = true ]; then
        echo -e "${YELLOW}⚠️ 部分备份成功${NC}"
    else
        echo -e "${RED}❌ 备份失败（未检测到路径或权限不足）${NC}"
    fi
}

restore_config() {
    local restored=false
    local restore_fail=false
    
    if su -c "[ -f '$(dirname "$APP_CONFIG_PATH")/Config_backup.tar.gz' ]"; then
        local app_parent=$(dirname "$APP_CONFIG_PATH")
        su -c "rm -rf '$APP_CONFIG_PATH' && cd '$app_parent' && tar -xzf 'Config_backup.tar.gz'" >/dev/null 2>&1
        if [ $? -eq 0 ]; then restored=true; else restore_fail=true; fi
    fi
    if su -c "[ -f '$(dirname "$MODULE_CONFIG_PATH")/Config_backup.tar.gz' ]"; then
        local mod_parent=$(dirname "$MODULE_CONFIG_PATH")
        su -c "rm -rf '$MODULE_CONFIG_PATH' && cd '$mod_parent' && tar -xzf 'Config_backup.tar.gz'" >/dev/null 2>&1
        if [ $? -eq 0 ]; then restored=true; else restore_fail=true; fi
    fi
    
    if [ "$restored" = true ] && [ "$restore_fail" = false ]; then
        echo -e "${GREEN}✅ 恢复成功${NC}"
    elif [ "$restored" = true ] && [ "$restore_fail" = true ]; then
        echo -e "${YELLOW}⚠️ 部分恢复成功${NC}"
    else
        echo -e "${RED}❌ 恢复失败（未找到备份文件）${NC}"
    fi
}

import_beixuan() {
    detect_paths
    local imported=false
    local import_fail=false
    
    if [ "$APP_EXISTS" = true ]; then
        if [ ! -f "$SCRIPT_DIR/$APP_ZIP_FILE" ]; then 
            import_fail=true
        else
            su -c "mkdir -p '$APP_CONFIG_PATH'"
            extract_zip "$APP_ZIP_FILE" "$APP_CONFIG_PATH" >/dev/null 2>&1
            if [ $? -eq 0 ]; then imported=true; else import_fail=true; fi
        fi
    fi
    
    if [ "$MODULE_EXISTS" = true ]; then
        if [ ! -f "$SCRIPT_DIR/$MODULE_ZIP_FILE" ]; then 
            import_fail=true
        else
            su -c "mkdir -p '$MODULE_CONFIG_PATH'"
            extract_zip "$MODULE_ZIP_FILE" "$MODULE_CONFIG_PATH" >/dev/null 2>&1
            if [ $? -eq 0 ]; then imported=true; else import_fail=true; fi
        fi
    fi

    if [ "$imported" = true ] && [ "$import_fail" = false ]; then
        if [ "$APP_EXISTS" = true ] && [ "$MODULE_EXISTS" = true ]; then
            echo -e "${GREEN}✅ APP导入配置成功${NC}"
            echo -e "${GREEN}✅ 模块导入配置成功${NC}"
        elif [ "$APP_EXISTS" = true ]; then
            echo -e "${GREEN}✅ APP导入配置成功${NC}"
        elif [ "$MODULE_EXISTS" = true ]; then
            echo -e "${GREEN}✅ 模块导入配置成功${NC}"
        fi
    elif [ "$imported" = true ] && [ "$import_fail" = true ]; then
        echo -e "${YELLOW}⚠️ 部分导入成功（请检查文件或路径）${NC}"
    else
        echo -e "${RED}❌ 导入配置失败${NC}"
    fi
}

buy_license() {
    echo -e "${YELLOW}正在跳转...${NC}"
    su -c "am start -a android.intent.action.VIEW -d '$SHOP_URL'" >/dev/null 2>&1
}

# ------------------ 交互菜单 ------------------
# 这个函数只执行一次
show_menu() {
    echo
    echo -e "${CYAN}==========================================${NC}"
    echo -e "${CYAN}           配 置 管 理 菜 单${NC}"
    echo -e "${CYAN}------------------------------------------${NC}"
    echo -e "${CYAN}  1) 安装模块版本${NC}"
    echo -e "${CYAN}  2) 安装APP版本${NC}"
    echo -e "${CYAN}  3) 备份配置${NC}"
    echo -e "${CYAN}  4) 恢复备份配置${NC}"
    echo -e "${CYAN}  5) 导入北玄配置${NC}"
    echo -e "${CYAN}  6) 购买卡密${NC}"
    echo -e "${CYAN}  0) 退出${NC}"
    echo -e "${CYAN}==========================================${NC}"
}

main() {
    echo -e "${GREEN}此配置为个人使用配置  效果不同属于正常${NC}"
    while true; do
        echo -e "${YELLOW}请输入“我已知晓”并回车: ${NC}"
        read confirm
        if [ "$confirm" = "我已知晓" ]; then
            break
        else
            echo -e "${RED}输入错误，请重新输入“我已知晓”并回车。${NC}"
        fi
    done

    auto_download

    # 【核心修改】在循环外只打印一次菜单
    show_menu

    while true; do
        echo -e "${YELLOW}请输入序号并回车: ${NC}"
        read choice
        case "$choice" in
            1) echo; install_module ;;
            2) echo; install_apk ;;
            3) echo; backup_config ;;
            4) echo; restore_config ;;
            5) echo; import_beixuan ;;
            6) echo; buy_license ;;
            0|q|Q) echo "已退出"; exit 0 ;;
            *)  echo -e "${RED}⚠️ 无效序号: $choice${NC}" ;;
        esac
        echo # 每次执行完，空一行，防止和下面的提示粘在一起
    done
}

main