# 修改记录：2026-07-19 软 SPI + USART3 调试第一版

## 任务背景

目标是让 STM32 通过软件 SPI 控制 FPGA，先打通最基础的通信链路，再逐步扩展到 LED 编码控制。

## 修改前状态

- 当前分支：`main`
- 远程仓库：`origin https://github.com/Komeiji-Satori-1/MCU_FPGA.git`
- 说明：工作区已有用户预改动，未回滚。

## 需求与方案

- SPI 模式：先按模式 0 处理
- 引脚分配：
  - `PC1` = `MOSI`
  - `PC2` = `MISO`
  - `PA11` = `NSS`
  - `PA12` = `SCK`
  - `PI9` = `FPGA_RST`
- 调试口：`USART3`
- 协议：先用 `1/2/3/4/0/a` 对应 LED 控制码，后续可与 FPGA 侧协议同步

## 修改文件

- `MCU/Core/Src/gpio.c`
- `MCU/Core/Src/main.c`
- `MCU/MCU.ioc`

## 修改内容

- 将 `MISO` 改为输入
- 将 `NSS` 空闲态改为高电平，`SCK` 保持低电平
- 在 `main.c` 中加入软件 SPI 发送、复位脉冲、USART3 文本调试和按键命令映射
- 补充本次修改记录

## 验证结果

- 尚未编译验证
- 尚未上板验证

## 风险说明

- 当前按 SPI 模式 0 实现，若 FPGA 侧时序不同，需要同步调整
- LED 编码值需要与 FPGA 侧解码逻辑保持一致

## 回退方案

- 回退 `gpio.c`、`main.c`、`MCU.ioc` 中本次改动即可
