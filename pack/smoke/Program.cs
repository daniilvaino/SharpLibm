using System;
using SharpLibm;

int failures = 0;
void Check(string what, double got, double want)
{
    bool ok = BitConverter.DoubleToInt64Bits(got) == BitConverter.DoubleToInt64Bits(want);
    Console.WriteLine($"{(ok ? "ok  " : "FAIL")} {what} = {got:R} (want {want:R})");
    if (!ok) failures++;
}

Check("fmod(7.5, 2)", Libm.fmod(7.5, 2), 1.5);
Check("floor(-0.5)", Libm.floor(-0.5), -1.0);
Check("sqrt(2)", Libm.sqrt(2), Math.Sqrt(2));
Check("exp(1)", Libm.exp(1), Math.E);
Check("pow(2, 0.5)", Libm.pow(2, 0.5), Math.Sqrt(2));
Check("sin(pi/6)", Libm.sin(Math.PI / 6), 0.49999999999999994);
Check("log(e)", Libm.log(Math.E), 1.0);
Check("expf(0)", Libm.expf(0f), 1.0);

#if SHARPLIBM_EXPORTS
Console.WriteLine("SHARPLIBM_EXPORTS defined");
#endif

return failures == 0 ? 0 : 1;
