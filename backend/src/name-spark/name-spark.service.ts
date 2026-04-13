import {
	Injectable,
	NotFoundException,
	NotImplementedException,
} from "@nestjs/common";
import { nameSeed } from "./data/name-seed";
import { SearchNameSparkDto } from "./dto/search-name-spark.dto";
import { UpdateNameFavoriteDto } from "./dto/update-name-favorite.dto";
import { NameDetail, NameSearchResult } from "./name-spark.types";
import { NameGender } from "../shared/enums/name-gender.enum";

function cloneSeedNames(): NameDetail[] {
	return nameSeed.map((item) => ({
		...item,
		styles: [...item.styles],
	}));
}

@Injectable()
export class NameSparkService {
	private readonly names = cloneSeedNames();

	search(input: SearchNameSparkDto): NameSearchResult[] {
		const { gender, origins, startingLetter, limit } = input;

		const scored = this.names
			.map((name) => {
				let score = 0;

				if (gender) {
					if (
						name.gender === gender ||
						name.gender === NameGender.Unisex
					) {
						score += 40;
					}
				}

				if (origins && origins.length > 0) {
					if (origins.includes(name.origin)) {
						score += 40;
					}
				}

				if (startingLetter) {
					if (
						name.name[0].toUpperCase() ===
						startingLetter.toUpperCase()
					) {
						score += 20;
					}
				}

				return { name, score };
			})
			.filter((entry) => entry.score > 0)
			.sort(
				(a, b) =>
					b.score - a.score || a.name.name.localeCompare(b.name.name),
			);

		const capped = scored.slice(0, limit ?? 10);
		return capped.map((entry) =>
			this.toSearchResult(entry.name, entry.score),
		);
	}

	getNameDetail(id: string): NameDetail {
		const name = this.findNameOrThrow(id);
		return this.toDetail(name);
	}

	updateFavorite(id: string, input: UpdateNameFavoriteDto): NameDetail {
		const name = this.findNameOrThrow(id);
		name.isFavorite = input.isFavorite;
		return this.toDetail(name);
	}

	private findNameOrThrow(id: string): NameDetail {
		const name = this.names.find((entry) => entry.id === id);

		if (!name) {
			throw new NotFoundException(`Name ${id} was not found.`);
		}

		return name;
	}

	protected toSearchResult(
		name: NameDetail,
		matchScore: number,
	): NameSearchResult {
		return {
			id: name.id,
			name: name.name,
			meaning: name.meaning,
			gender: name.gender,
			origin: name.origin,
			matchScore,
			isFavorite: name.isFavorite,
		};
	}

	protected toDetail(name: NameDetail): NameDetail {
		return {
			...name,
			styles: [...name.styles],
		};
	}
}
