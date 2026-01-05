#!/bin/bash

# Tuna Java Backend 启动脚本
# 使用方法:
#   ./start.sh start    - 启动所有服务
#   ./start.sh stop     - 停止所有服务
#   ./start.sh restart  - 重启所有服务
#   ./start.sh status   - 查看服务状态
#   ./start.sh logs     - 查看服务日志

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_DIR="$SCRIPT_DIR/pids"
LOG_DIR="$SCRIPT_DIR/logs"
JACOCO_LIB_DIR="/Users/jifei.fu/project/qa/orbit/jacoco/lib"
JACOCO_AGENT_JAR=""

# 创建必要的目录
mkdir -p "$PID_DIR"
mkdir -p "$LOG_DIR"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查Java和Maven是否安装
check_dependencies() {
    if ! command -v java &> /dev/null; then
        echo -e "${RED}错误: 未找到Java，请先安装Java 11或更高版本${NC}"
        exit 1
    fi
    
    if ! command -v mvn &> /dev/null; then
        echo -e "${RED}错误: 未找到Maven，请先安装Maven${NC}"
        exit 1
    fi
}

# 检查并准备JaCoCo agent
prepare_jacoco_agent() {
    local local_jar="$SCRIPT_DIR/jacocoagent.jar"
    
    # 如果项目目录中已存在，直接使用
    if [ -f "$local_jar" ]; then
        JACOCO_AGENT_JAR="$local_jar"
        echo -e "${GREEN}找到 JaCoCo agent: $JACOCO_AGENT_JAR${NC}"
        return 0
    fi
    
    # 从指定目录拷贝
    local source_jar="$JACOCO_LIB_DIR/jacocoagent.jar"
    if [ ! -f "$source_jar" ]; then
        echo -e "${RED}错误: 未找到 jacocoagent.jar: $source_jar${NC}"
        return 1
    fi
    
    echo -e "${YELLOW}从 $JACOCO_LIB_DIR 拷贝 jacocoagent.jar 到项目目录...${NC}"
    cp "$source_jar" "$local_jar"
    if [ $? -ne 0 ]; then
        echo -e "${RED}错误: 拷贝 jacocoagent.jar 失败${NC}"
        return 1
    fi
    
    JACOCO_AGENT_JAR="$local_jar"
    echo -e "${GREEN}JaCoCo agent 准备完成: $JACOCO_AGENT_JAR${NC}"
    return 0
}

# 编译项目
build_project() {
    echo -e "${YELLOW}正在编译项目...${NC}"
    cd "$SCRIPT_DIR"
    mvn clean package -DskipTests
    if [ $? -ne 0 ]; then
        echo -e "${RED}编译失败！${NC}"
        exit 1
    fi
    echo -e "${GREEN}编译成功！${NC}"
}

# 启动API服务
start_api() {
    if [ -f "$PID_DIR/api.pid" ]; then
        PID=$(cat "$PID_DIR/api.pid")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}API服务已经在运行中 (PID: $PID)${NC}"
            return
        else
            rm -f "$PID_DIR/api.pid"
        fi
    fi
    
    echo -e "${YELLOW}正在启动API服务...${NC}"
    cd "$SCRIPT_DIR"
    
    # 构建Java启动命令
    JAVA_CMD="java"
    if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
        JAVA_CMD="$JAVA_CMD -javaagent:$JACOCO_AGENT_JAR=output=tcpserver,address=0.0.0.0,port=6300"
    fi
    JAVA_CMD="$JAVA_CMD -jar api/target/api-1.0.0.jar"
    
    # 打印启动命令到控制台和日志
    echo -e "${YELLOW}启动命令: $JAVA_CMD${NC}"
    echo "启动命令: $JAVA_CMD" >> "$LOG_DIR/api.log"
    
    nohup $JAVA_CMD >> "$LOG_DIR/api.log" 2>&1 &
    API_PID=$!
    echo $API_PID > "$PID_DIR/api.pid"
    
    # 等待服务启动
    sleep 3
    if ps -p "$API_PID" > /dev/null 2>&1; then
        if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
            echo -e "${GREEN}API服务启动成功 (PID: $API_PID, 端口: 8912, JaCoCo端口: 6300)${NC}"
        else
            echo -e "${GREEN}API服务启动成功 (PID: $API_PID, 端口: 8912)${NC}"
        fi
    else
        echo -e "${RED}API服务启动失败，请查看日志: $LOG_DIR/api.log${NC}"
        rm -f "$PID_DIR/api.pid"
        return 1
    fi
}

# 启动Admin服务
start_admin() {
    if [ -f "$PID_DIR/admin.pid" ]; then
        PID=$(cat "$PID_DIR/admin.pid")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}Admin服务已经在运行中 (PID: $PID)${NC}"
            return
        else
            rm -f "$PID_DIR/admin.pid"
        fi
    fi
    
    echo -e "${YELLOW}正在启动Admin服务...${NC}"
    cd "$SCRIPT_DIR"
    
    # 构建Java启动命令
    JAVA_CMD="java"
    if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
        JAVA_CMD="$JAVA_CMD -javaagent:$JACOCO_AGENT_JAR=output=tcpserver,address=0.0.0.0,port=6301"
    fi
    JAVA_CMD="$JAVA_CMD -jar admin/target/admin-1.0.0.jar"
    
    # 打印启动命令到控制台和日志
    echo -e "${YELLOW}启动命令: $JAVA_CMD${NC}"
    echo "启动命令: $JAVA_CMD" >> "$LOG_DIR/admin.log"
    
    nohup $JAVA_CMD >> "$LOG_DIR/admin.log" 2>&1 &
    ADMIN_PID=$!
    echo $ADMIN_PID > "$PID_DIR/admin.pid"
    
    # 等待服务启动
    sleep 3
    if ps -p "$ADMIN_PID" > /dev/null 2>&1; then
        if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
            echo -e "${GREEN}Admin服务启动成功 (PID: $ADMIN_PID, 端口: 8913, JaCoCo端口: 6301)${NC}"
        else
            echo -e "${GREEN}Admin服务启动成功 (PID: $ADMIN_PID, 端口: 8913)${NC}"
        fi
    else
        echo -e "${RED}Admin服务启动失败，请查看日志: $LOG_DIR/admin.log${NC}"
        rm -f "$PID_DIR/admin.pid"
        return 1
    fi
}

# 停止API服务
stop_api() {
    if [ ! -f "$PID_DIR/api.pid" ]; then
        echo -e "${YELLOW}API服务未运行${NC}"
        return
    fi
    
    PID=$(cat "$PID_DIR/api.pid")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}正在停止API服务 (PID: $PID)...${NC}"
        kill "$PID"
        sleep 2
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}强制停止API服务...${NC}"
            kill -9 "$PID"
        fi
        echo -e "${GREEN}API服务已停止${NC}"
    else
        echo -e "${YELLOW}API服务未运行${NC}"
    fi
    rm -f "$PID_DIR/api.pid"
}

# 停止Admin服务
stop_admin() {
    if [ ! -f "$PID_DIR/admin.pid" ]; then
        echo -e "${YELLOW}Admin服务未运行${NC}"
        return
    fi
    
    PID=$(cat "$PID_DIR/admin.pid")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}正在停止Admin服务 (PID: $PID)...${NC}"
        kill "$PID"
        sleep 2
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}强制停止Admin服务...${NC}"
            kill -9 "$PID"
        fi
        echo -e "${GREEN}Admin服务已停止${NC}"
    else
        echo -e "${YELLOW}Admin服务未运行${NC}"
    fi
    rm -f "$PID_DIR/admin.pid"
}

# 启动所有服务
start_all() {
    check_dependencies
    
    # 准备 JaCoCo agent
    prepare_jacoco_agent
    if [ $? -ne 0 ]; then
        echo -e "${YELLOW}警告: JaCoCo agent 准备失败，将不使用代码覆盖率收集功能${NC}"
        JACOCO_AGENT_JAR=""
    fi
    
    build_project
    start_api
    start_admin
    
    echo -e "\n${GREEN}所有服务启动完成！${NC}"
    echo -e "API服务: http://localhost:8912"
    echo -e "Admin服务: http://localhost:8913"
    if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
        echo -e "\n${YELLOW}JaCoCo代码覆盖率收集:${NC}"
        echo -e "  API服务 JaCoCo端口: 6300"
        echo -e "  Admin服务 JaCoCo端口: 6301"
        echo -e "  使用 JaCoCo CLI 连接这些端口可以获取覆盖率数据"
    fi
}

# 停止所有服务
stop_all() {
    stop_api
    stop_admin
    echo -e "\n${GREEN}所有服务已停止${NC}"
}

# 查看服务状态
show_status() {
    echo -e "${YELLOW}服务状态:${NC}\n"
    
    # 检查是否使用了 JaCoCo
    local use_jacoco=false
    if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
        use_jacoco=true
    else
        # 尝试重新检查
        prepare_jacoco_agent > /dev/null 2>&1
        if [ -n "$JACOCO_AGENT_JAR" ] && [ -f "$JACOCO_AGENT_JAR" ]; then
            use_jacoco=true
        fi
    fi
    
    if [ -f "$PID_DIR/api.pid" ]; then
        PID=$(cat "$PID_DIR/api.pid")
        if ps -p "$PID" > /dev/null 2>&1; then
            if [ "$use_jacoco" = true ]; then
                echo -e "${GREEN}API服务: 运行中 (PID: $PID, 端口: 8912, JaCoCo端口: 6300)${NC}"
            else
                echo -e "${GREEN}API服务: 运行中 (PID: $PID, 端口: 8912)${NC}"
            fi
        else
            echo -e "${RED}API服务: 已停止 (PID文件存在但进程不存在)${NC}"
        fi
    else
        echo -e "${RED}API服务: 未运行${NC}"
    fi
    
    if [ -f "$PID_DIR/admin.pid" ]; then
        PID=$(cat "$PID_DIR/admin.pid")
        if ps -p "$PID" > /dev/null 2>&1; then
            if [ "$use_jacoco" = true ]; then
                echo -e "${GREEN}Admin服务: 运行中 (PID: $PID, 端口: 8913, JaCoCo端口: 6301)${NC}"
            else
                echo -e "${GREEN}Admin服务: 运行中 (PID: $PID, 端口: 8913)${NC}"
            fi
        else
            echo -e "${RED}Admin服务: 已停止 (PID文件存在但进程不存在)${NC}"
        fi
    else
        echo -e "${RED}Admin服务: 未运行${NC}"
    fi
}

# 查看日志
show_logs() {
    if [ ! -f "$LOG_DIR/api.log" ] && [ ! -f "$LOG_DIR/admin.log" ]; then
        echo -e "${YELLOW}暂无日志文件${NC}"
        return
    fi
    
    echo -e "${YELLOW}查看日志 (按Ctrl+C退出)...${NC}\n"
    tail -f "$LOG_DIR/api.log" "$LOG_DIR/admin.log" 2>/dev/null
}

# 主函数
case "$1" in
    start)
        start_all
        ;;
    stop)
        stop_all
        ;;
    restart)
        stop_all
        sleep 2
        start_all
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs
        ;;
    *)
        echo "使用方法: $0 {start|stop|restart|status|logs}"
        echo ""
        echo "命令说明:"
        echo "  start   - 编译并启动所有服务"
        echo "  stop    - 停止所有服务"
        echo "  restart - 重启所有服务"
        echo "  status  - 查看服务状态"
        echo "  logs    - 查看服务日志"
        exit 1
        ;;
esac

exit 0

