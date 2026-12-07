package com.sams;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(properties = {
		"SPRING_DATASOURCE_URL=jdbc:postgresql://localhost:5432/sams",
		"SPRING_DATASOURCE_USERNAME=test",
		"SPRING_DATASOURCE_PASSWORD=test",
		"SPRING_DATA_REDIS_HOST=localhost",
		"SPRING_DATA_REDIS_PORT=6379",
		"SPRING_DATA_REDIS_PASSWORD=test",
		"spring.datasource.hikari.initialization-fail-timeout=-1"
})
class SamsApplicationTests {

	@Test
	void contextLoads() {
	}

}
