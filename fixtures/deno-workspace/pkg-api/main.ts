import { fixtureName } from "@baf/pkg-core";
import { z } from "zod";
console.log(z.string().parse(fixtureName));
