package com.tlahtolli.api.service;

import java.text.Normalizer;
import java.util.List;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * Nombres de usuario no permitidos (ct_blocked_words): ofensivos o reservados. Quien elige uno ve
 * «Ese usuario ya está ocupado», igual que si existiera, para no dar pistas de qué variante sí pasa.
 * <p>
 * Se compara normalizado: sin acentos ni mayúsculas, números tipo leet a letras (p0t0 → poto), sin signos
 * y sin letras repetidas (puuuto → puto).
 * <ul>
 *   <li>exact: el usuario completo o una de sus partes (separadas por . _ o números) es la palabra</li>
 *   <li>contains: la palabra en cualquier parte</li>
 * </ul>
 */
@Service
public class UsernamePolicy {

    private static final Logger log = LoggerFactory.getLogger(UsernamePolicy.class);
    private static final long TTL_MS = 5 * 60_000L;

    record Word(String word, boolean contains) {}

    private final JdbcTemplate jdbc;
    private volatile List<Word> words = List.of();
    private volatile long loadedAt = 0;

    public UsernamePolicy(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** true si el usuario se puede usar. */
    public boolean allowed(String username) {
        return blockedBy(username, words()) == null;
    }

    /** Vuelve a leer el catálogo (el monitor lo acaba de cambiar). */
    public void reload() {
        loadedAt = 0;
    }

    private List<Word> words() {
        if (System.currentTimeMillis() - loadedAt > TTL_MS) {
            try {
                words = jdbc.query("select word, match from ct_blocked_words",
                        (rs, i) -> new Word(squash(rs.getString("word")), "contains".equals(rs.getString("match"))))
                        .stream().filter(w -> !w.word().isEmpty()).toList();
                loadedAt = System.currentTimeMillis();
            } catch (Exception e) {
                // Sin la tabla (base sin migrar) no se bloquea nada
                log.warn("[usuarios] no se pudo leer ct_blocked_words: {}", e.getMessage());
                loadedAt = System.currentTimeMillis();
            }
        }
        return words;
    }

    /** La palabra que lo bloquea, o null. */
    static String blockedBy(String username, List<Word> words) {
        if (username == null || username.isBlank() || words.isEmpty()) return null;
        String whole = squash(username);
        List<String> parts = java.util.Arrays.stream(plain(username).split("[^a-z]+"))
                .map(UsernamePolicy::collapse).filter(p -> !p.isEmpty()).toList();
        for (Word w : words) {
            if (w.contains() ? whole.contains(w.word()) : whole.equals(w.word()) || parts.contains(w.word()))
                return w.word();
        }
        return null;
    }

    /** Sin acentos ni mayúsculas, sin leet; conserva los separadores (para partir en partes). */
    static String plain(String s) {
        String n = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}", "").toLowerCase(Locale.ROOT);
        StringBuilder b = new StringBuilder(n.length());
        for (char c : n.toCharArray()) {
            b.append(switch (c) {
                case '0' -> 'o'; case '1', '!' -> 'i'; case '3' -> 'e'; case '4', '@' -> 'a';
                case '5', '$' -> 's'; case '7' -> 't'; case '8' -> 'b';
                default -> c;
            });
        }
        return b.toString();
    }

    /** Todo junto: solo letras, sin repetidas. */
    static String squash(String s) {
        return s == null ? "" : collapse(plain(s).replaceAll("[^a-z]", ""));
    }

    private static String collapse(String s) {
        return s.replaceAll("(.)\\1+", "$1");
    }
}
