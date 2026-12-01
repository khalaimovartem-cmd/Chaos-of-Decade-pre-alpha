Includes = {
    "buttonstate.fxh"
}

PixelShader =
{
    Samplers =
    {
        Photograph =
        {
            Index = 0
            MagFilter = "Linear"
            MinFilter = "Linear"
            MipFilter = "None"
            AddressU = "Clamp"
            AddressV = "Clamp"
        }
    }
}

VertexStruct VS_OUTPUT
{
    float4 Position : PDX_POSITION;
    float2 UV : TEXCOORD0;
};

VertexShader =
{
    MainCode MenuVertex
    [[
        VS_OUTPUT main(const VS_INPUT input)
        {
            VS_OUTPUT output;
            output.Position = mul(WorldViewProjectionMatrix, float4(input.vPosition.xyz, 1.0));
            output.UV = input.vTexCoord + Offset;
            return output;
        }
    ]]
}

PixelShader =
{
    MainCode MenuVhs
    [[
        float Noise(float2 seed)
        {
            return frac(sin(dot(seed, float2(12.9898, 78.233))) * 43758.5453);
        }

        float4 main(VS_OUTPUT input) : PDX_COLOR
        {
            float2 uv = input.UV;
            float frame = floor(Time * 12.0);

            // Each tracking band enters and exits outside the visible image.
            float phase = frac(Time / 5.2);
            float bandY = phase * 1.18 - 0.09;
            float distanceToBand = abs(uv.y - bandY);
            float head = 1.0 - smoothstep(0.002, 0.014, distanceToBand);
            float tail = 1.0 - smoothstep(0.008, 0.034, distanceToBand);
            float row = floor(uv.y * 525.0);

            // Keep the whole picture stable to within a few pixels, with a brief local mistrack.
            float jitter = (Noise(float2(frame, 7.0)) - 0.5) * 0.0017;
            float weave = sin(Time * 2.8) * 0.00039;
            float rowSlip = (Noise(float2(row, frame)) - 0.5) * 0.0060 * head;
            float2 shifted = uv + float2(jitter + weave + rowSlip, sin(Time * 4.2) * 0.00028);
            float chroma = 0.00028 + head * 0.0014;

            float4 signal = tex2D(Photograph, shifted);
            signal.r = tex2D(Photograph, shifted + float2(chroma, 0.0)).r;
            signal.b = tex2D(Photograph, shifted - float2(chroma, 0.0)).b;

            float scanline = 0.5 + 0.5 * sin((uv.y * 360.0 - Time * 0.28) * 6.2831853);
            float speckle = Noise(float2(floor(uv.x * 340.0) + frame * 0.7, row)) - 0.5;
            signal.rgb = saturate(signal.rgb * (1.0 - scanline * 0.021 - tail * 0.030)
                + speckle * (0.007 + head * 0.071)
                + tail * float3(0.005, 0.008, 0.011));

            return signal * Color;
        }
    ]]
}

BlendState BlendState
{
    BlendEnable = yes
    SourceBlend = "src_alpha"
    DestBlend = "inv_src_alpha"
}

Effect Up
{
    VertexShader = "MenuVertex"
    PixelShader = "MenuVhs"
}

Effect Over
{
    VertexShader = "MenuVertex"
    PixelShader = "MenuVhs"
}

Effect Down
{
    VertexShader = "MenuVertex"
    PixelShader = "MenuVhs"
}

Effect Disable
{
    VertexShader = "MenuVertex"
    PixelShader = "MenuVhs"
}
