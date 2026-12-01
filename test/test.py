
# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


# Tabla de segmentos para display de cátodo común.
# Bit 0 = A, bit 1 = B, ..., bit 6 = G.
SEGMENTOS = [
    0x3F,  # 0
    0x06,  # 1
    0x5B,  # 2
    0x4F,  # 3
    0x66,  # 4
    0x6D,  # 5
    0x7D,  # 6
    0x07,  # 7
    0x7F,  # 8
    0x6F,  # 9
    0x77,  # A
    0x7C,  # b
    0x39,  # C
    0x5E,  # d
    0x79,  # E
    0x71   # F
]


async def comprobar_salidas(dut, valor):
    """Comprueba display y salida binaria para el DAC."""

    await Timer(1, unit="ns")

    display = int(dut.uo_out.value)
    dac = int(dut.uio_out.value)
    habilitacion = int(dut.uio_oe.value)

    assert display == SEGMENTOS[valor], (
        f"Display incorrecto para {valor:X}: "
        f"esperado {SEGMENTOS[valor]:02X}, recibido {display:02X}"
    )

    assert dac == valor, (
        f"DAC incorrecto: esperado {valor:X}, recibido {dac:X}"
    )

    assert habilitacion == 0x0F, (
        f"UIO_OE incorrecto: esperado 0F, recibido {habilitacion:02X}"
    )


async def generar_tick(dut):
    """
    Acelera el divisor para generar un pulso de conteo.
    Solo se utiliza durante la simulación RTL.
    """

    dut.user_project.div_cont.value = 49999998
    dut.user_project.tick_1hz.value = 0

    # Ciclo 1: divisor llega a 49,999,999.
    # Ciclo 2: genera tick_1hz.
    # Ciclo 3: el contador utiliza el pulso.
    await ClockCycles(dut.clk, 3)


@cocotb.test()
async def test_contador_basys2(dut):

    dut._log.info("INICIO DE PRUEBAS: CONTADOR BASYS2")

    # -------------------------------------------------
    # CONFIGURACIÓN DEL RELOJ
    # -------------------------------------------------

    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0

    # -------------------------------------------------
    # 1. RESET GLOBAL
    # -------------------------------------------------

    dut._log.info("Prueba 1: Reset global")

    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 3)
    dut.rst_n.value = 1

    await comprobar_salidas(dut, 0)

    # -------------------------------------------------
    # 2. SALIDAS DEL DAC
    # -------------------------------------------------

    dut._log.info("Prueba 2: Habilitación de pines DAC")

    assert int(dut.uio_oe.value) == 0x0F

    # -------------------------------------------------
    # 3. CONTEO ASCENDENTE
    # -------------------------------------------------

    dut._log.info("Prueba 3: Conteo ascendente")

    dut.ui_in.value = 0x02  # Dirección ascendente

    for valor in range(1, 16):
        await generar_tick(dut)
        await comprobar_salidas(dut, valor)

    # Comprobar desbordamiento: F -> 0
    await generar_tick(dut)
    await comprobar_salidas(dut, 0)

    # -------------------------------------------------
    # 4. CONTEO DESCENDENTE
    # -------------------------------------------------

    dut._log.info("Prueba 4: Conteo descendente")

    dut.ui_in.value = 0x00  # Dirección descendente

    # Comprobar desbordamiento: 0 -> F
    await generar_tick(dut)
    await comprobar_salidas(dut, 15)

    for valor in range(14, -1, -1):
        await generar_tick(dut)
        await comprobar_salidas(dut, valor)

    # -------------------------------------------------
    # 5. RESET MANUAL
    # -------------------------------------------------

    dut._log.info("Prueba 5: Reset manual")

    dut.ui_in.value = 0x01
    await ClockCycles(dut.clk, 2)
    await comprobar_salidas(dut, 0)

    dut.ui_in.value = 0x02
    await generar_tick(dut)
    await comprobar_salidas(dut, 1)

    dut._log.info("TODAS LAS PRUEBAS FINALIZARON CORRECTAMENTE")

