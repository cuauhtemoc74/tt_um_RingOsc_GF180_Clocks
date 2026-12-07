# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer

@cocotb.test()
async def test_project(dut):
    dut._log.info("Starting Ring Oscillator and Clock Divider test")

    # Reloj de entrada: 50 MHz, periodo completo de 20 ns.
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # Inicialización y reset.
    dut.ena.value = 1
    dut.ui_in.value = 0x20       # Todos los Ring Oscillators apagados
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 5)
    await Timer(1, unit="ns")

    # Verificar las salidas durante reset.
    out = int(dut.uo_out.value)
    assert (out & 0x0F) == 0x0F
    assert ((out >> 4) & 0x0F) == 0x00
    assert int(dut.uio_out.value) == 0

    # Liberar reset lejos del flanco activo del reloj.
    dut.rst_n.value = 1
    await Timer(1, unit="ns")

    # Verificar salida de 100 kHz: primer cambio después de 250 ciclos.
    await ClockCycles(dut.clk, 249)
    await Timer(1, unit="ns")

    out = int(dut.uo_out.value)
    assert ((out >> 4) & 0x0F) == 0x00

    await ClockCycles(dut.clk, 1)
    await Timer(1, unit="ns")

    out = int(dut.uo_out.value)
    assert ((out >> 4) & 0x0F) == 0x01

    # Verificar salida de 10 kHz: primer cambio después de 2500 ciclos.
    await ClockCycles(dut.clk, 2250)
    await Timer(1, unit="ns")

    out = int(dut.uo_out.value)
    assert ((out >> 4) & 0x0F) == 0x02

    # Verificar salida de 1 kHz: primer cambio después de 25000 ciclos.
    await ClockCycles(dut.clk, 22500)
    await Timer(1, unit="ns")

    out = int(dut.uo_out.value)
    assert ((out >> 4) & 0x0F) == 0x04

    # Verificar que los RO permanecen apagados y el contador no avanza.
    assert (out & 0x0F) == 0x0F
    assert int(dut.uio_out.value) == 0

    dut._log.info("Ring Oscillator and Clock Divider test completed successfully")
    
