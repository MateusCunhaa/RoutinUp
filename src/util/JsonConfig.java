package util;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonDeserializer;
import com.google.gson.JsonSerializer;

import java.time.LocalDate;

public class JsonConfig {
    // Cria construtor de configuração GSON
    private static final Gson gson = new GsonBuilder()
            // Metodo utilizado para registrar uma regra personalizada de conversão (Indica dado recebera essa regra)
            .registerTypeAdapter(LocalDate.class,
                    //
                    (JsonSerializer<LocalDate>)
                    (data, tipo, contexto) ->
            data == null ? null : new com.google.gson.JsonPrimitive(data.toString())).registerTypeAdapter(LocalDate.class, (JsonDeserializer<LocalDate>)
            (json, tipo, contexto) -> json == null || json.isJsonNull() ? null : LocalDate.parse(json.getAsString())
    ).serializeNulls().create();

    public static Gson getGson() {

        return gson;
    }


}
