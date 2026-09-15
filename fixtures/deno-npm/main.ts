import _ from "lodash";
import { z } from "zod";
const value = z.string().parse("baf");
console.log(_.upperCase(value));
