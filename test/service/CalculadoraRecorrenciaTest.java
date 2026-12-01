package service;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import model.Recorrencia;
import model.TipoRecorrencia;

import static org.junit.jupiter.api.Assertions.*;

public class CalculadoraRecorrenciaTest {

    // Anotação (Indicar como método deve ser interpretados ou tratados pelo compilador, ferramentas ou frameworks.)
    @Test
    void deveExecutarApenasNaDataDeInicioQuandoNunca() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de ocorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.NUNCA);
    }
}