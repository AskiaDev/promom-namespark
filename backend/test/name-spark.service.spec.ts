import { NotFoundException } from "@nestjs/common";
import { NameSparkService } from "../src/name-spark/name-spark.service";
import { NameGender } from "../src/shared/enums/name-gender.enum";

describe("NameSparkService", () => {
	let service: NameSparkService;

	beforeEach(() => {
		service = new NameSparkService();
	});

	it("throws a not found error for an unknown name id", () => {
		expect(() => service.getNameDetail("missing-name")).toThrow(
			NotFoundException,
		);
	});

	it("returns matching names filtered by gender, including unisex", () => {
		const results = service.search({ gender: NameGender.Girl });

		expect(results.length).toBeGreaterThan(0);
		expect(
			results.every(
				(r) =>
					r.gender === NameGender.Girl ||
					r.gender === NameGender.Unisex,
			),
		).toBe(true);
	});
});
