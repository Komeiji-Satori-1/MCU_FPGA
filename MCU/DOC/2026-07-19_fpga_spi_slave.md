# 修改记录：2026-07-19 FPGA SPI 从机

## 任务背景

STM32 端已使用软件 SPI 通过 `SCK/MOSI/MISO/NSS/FPGA_RST` 与 FPGA 通信，需要在 FPGA 侧补齐对应从机逻辑。

## 修改前状态

- FPGA 工程只有 `qpf/qsf` 和硬件说明文档，没有 HDL 源码。
- MCU 端协议已明确为 SPI mode 0，单字节命令，`NSS` 低有效，`FPGA_RST` 低有效脉冲复位。

## 修改文件

- `FPGA/Slave_FPGA.v`
- `FPGA/Slave_FPGA.qsf`
- `FPGA/tb_Slave_FPGA.v`

## 修改内容

- 新增 Verilog 顶层 `Slave_FPGA`。
- 采用板载 `CLK50` 做同步采样，`SCK/NSS/MOSI` 先同步后判边沿。
- 将 MCU 发送的 `0x00/0x01/0x02/0x04/0x08/0x0F` 映射为 4 位 LED 状态。
- 默认把 `MISO` 回送为当前 LED 状态低 4 位。
- 补充 `Y13/V13/T13/T12/W14`、`G1` 和 LED 引脚约束，IO 标准设为 `3.3-V LVTTL`。

## 影响范围

- 只影响 FPGA 通信链路和 LED 输出。
- 不修改 MCU 端现有通信代码。

## 验证情况

- 已完成代码静态检查。
- 已用 ModelSim 完成编译与仿真，测试台通过。
- Quartus 语法问题已改为同步采样结构，等待你本地重新跑 `Analysis & Elaboration`。

## 风险说明

- `LED_ACTIVE_LOW = 1'b1` 按常见板卡 LED 低有效处理；若实物极性相反，需要改该参数。
