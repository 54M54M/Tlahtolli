package com.tlahtolli.api.service;

import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.util.AppTime;

/**
 * Repaso de errores: cuenta las palabras que el usuario falla y acierta en el idioma que está estudiando
 * (ta_users.current_lang). Al terminar cada lección el front manda las falladas y las acertadas; el repaso toma
 * las que más se fallan (más fallos que aciertos). Terminar un repaso da tomīn una vez al día (tomin.repaso_errores).
 */
@Service
public class MistakeService {

    private static final Logger LOGGER = LoggerFactory.getLogger(MistakeService.class);

    static final int MAX_WORDS = 40;      // por envío
    static final int MAX_LENGTH = 500;
    public static final int REVIEW_SIZE = 12;

    private final JdbcTemplate jdbc;
    private final TominService tomin;

    public MistakeService(JdbcTemplate jdbc, TominService tomin) {
        this.jdbc = jdbc;
        this.tomin = tomin;
    }

    /** Suma fallos y aciertos. Una palabra que está en las dos listas cuenta como fallo. */
    @Transactional
    public void record(Integer userId, List<String> misses, List<String> hits) {
        Integer lang = currentLang(userId);
        if (lang == null) return;
        Set<String> missed = clean(misses);
        Set<String> right = clean(hits);
        right.removeAll(missed);
        for (String w : missed) {
            jdbc.update("""
                    insert into ta_word_mistakes (user_id, language_id, word, misses, last_miss) values (?, ?, ?, 1, now())
                    on conflict (user_id, language_id, word) do update set misses = ta_word_mistakes.misses + 1, last_miss = now()
                    """, userId, lang, w);
        }
        // Los aciertos solo cuentan para palabras que ya se habían fallado (no se llena la tabla de palabras fáciles)
        for (String w : right) {
            jdbc.update("""
                    update ta_word_mistakes set hits = hits + 1 where user_id = ? and language_id = ? and word = ?
                    """, userId, lang, w);
        }
        if (!missed.isEmpty()) LOGGER.info("[errores] userId={} falló {} palabra(s), acertó {}", userId, missed.size(), right.size());
    }

    /** Palabras para repasar: [{ word, misses, hits }] (las que más se fallan primero). */
    public List<Map<String, Object>> review(Integer userId) {
        Integer lang = currentLang(userId);
        if (lang == null) return List.of();
        return jdbc.queryForList("""
                select word, misses, hits from ta_word_mistakes
                 where user_id = ? and language_id = ? and misses > hits
                 order by (misses - hits) desc, last_miss desc
                 limit ?
                """, userId, lang, REVIEW_SIZE);
    }

    /** Repaso de errores terminado: guarda lo que pasó y paga tomīn una vez al día. { tomin, earned } */
    @Transactional
    public Map<String, Object> finish(Integer userId, List<String> misses, List<String> hits) {
        record(userId, misses, hits);
        int amount = tomin.value("tomin.repaso_errores");
        boolean paid = tomin.earn(userId, amount, "repaso_errores", "errores:" + AppTime.today());
        Map<String, Object> m = new HashMap<>();
        m.put("earned", paid ? amount : 0);
        m.put("tomin", tomin.wallet(userId).tomin());
        m.put("left", review(userId).size());
        return m;
    }

    private Integer currentLang(Integer userId) {
        // current_lang puede ser null (sin idioma elegido): findFirst() no acepta null
        List<Integer> rows = jdbc.query("select current_lang from ta_users where id = ?", (rs, i) -> (Integer) rs.getObject(1), userId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    static Set<String> clean(List<String> words) {
        Set<String> out = new LinkedHashSet<>();
        if (words == null) return out;
        for (String w : words) {
            if (w == null) continue;
            String t = w.trim();
            if (t.isEmpty() || t.length() > MAX_LENGTH) continue;
            out.add(t);
            if (out.size() >= MAX_WORDS) break;
        }
        return out;
    }
}
