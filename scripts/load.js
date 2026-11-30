import http from "k6/http";
import { check } from "k6";

export const options = {
  scenarios: {
    steady: {
      executor: "constant-arrival-rate",
      rate: 5,
      timeUnit: "1s",
      duration: __ENV.DURATION || "15m",
      preAllocatedVUs: 10,
      maxVUs: 20,
    },
  },
};

export default function () {
  const res = http.get(`http://${__ENV.ALB}/`);
  check(res, { "status 200": (r) => r.status === 200 });
}