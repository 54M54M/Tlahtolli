package com.tlahtolli.api;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.boot.test.context.SpringBootTest;

/**
 * Levanta el contexto completo: necesita base de datos y JWT_SECRET.
 * Solo corre si existe DB_URL (en local o en un CI con base); las pruebas unitarias no lo necesitan.
 */
@SpringBootTest
@EnabledIfEnvironmentVariable(named = "DB_URL", matches = ".+")
class ApiTlahtolliAdminDasboardApplicationTests {

	@Test
	void contextLoads() {
	}

}
