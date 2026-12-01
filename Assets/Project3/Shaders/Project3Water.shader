// Simple URP water for Project 3: two scrolling normal maps, sky reflection, fresnel and a sun/moon highlight.
Shader "Project3/URPWater"
{
    Properties
    {
        _DeepColor("Deep Color", Color) = (0.01, 0.07, 0.18, 1)
        _ShallowColor("Shallow Tint", Color) = (0.05, 0.35, 0.5, 1)
        [NoScaleOffset] _NormalA("Normal A", 2D) = "bump" {}
        [NoScaleOffset] _NormalB("Normal B", 2D) = "bump" {}
        _TileA("Tile A (per unit)", Float) = 0.08
        _TileB("Tile B (per unit)", Float) = 0.19
        _SpeedA("Speed A (xy)", Vector) = (0.03, 0.015, 0, 0)
        _SpeedB("Speed B (xy)", Vector) = (-0.02, 0.035, 0, 0)
        _NormalStrength("Ripple Strength", Range(0, 3)) = 1.2
        _Roughness("Reflection Blur", Range(0, 1)) = 0.12
        _FresnelPower("Fresnel Power", Range(0.5, 8)) = 3.0
        _ReflectionBoost("Reflection Brightness", Range(0, 3)) = 1.4
        _SpecPower("Highlight Sharpness", Range(8, 512)) = 180
        _SpecIntensity("Highlight Intensity", Range(0, 8)) = 2.5
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            TEXTURE2D(_NormalA); SAMPLER(sampler_NormalA);
            TEXTURE2D(_NormalB);

            CBUFFER_START(UnityPerMaterial)
                half4 _DeepColor;
                half4 _ShallowColor;
                float _TileA;
                float _TileB;
                float4 _SpeedA;
                float4 _SpeedB;
                half _NormalStrength;
                half _Roughness;
                half _FresnelPower;
                half _ReflectionBoost;
                half _SpecPower;
                half _SpecIntensity;
            CBUFFER_END

            struct Attributes { float4 positionOS : POSITION; };
            struct Varyings   { float4 positionCS : SV_POSITION; float3 positionWS : TEXCOORD0; };

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionWS = TransformObjectToWorld(IN.positionOS.xyz);
                OUT.positionCS = TransformWorldToHClip(OUT.positionWS);
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float2 uvA = IN.positionWS.xz * _TileA + _Time.y * _SpeedA.xy;
                float2 uvB = IN.positionWS.xz * _TileB + _Time.y * _SpeedB.xy;
                half3 nA = UnpackNormalScale(SAMPLE_TEXTURE2D(_NormalA, sampler_NormalA, uvA), _NormalStrength);
                half3 nB = UnpackNormalScale(SAMPLE_TEXTURE2D(_NormalB, sampler_NormalA, uvB), _NormalStrength);
                // water plane faces up: tangent-space xy -> world xz
                half3 N = normalize(half3(nA.x + nB.x, 2.0, nA.y + nB.y));

                float3 V = normalize(_WorldSpaceCameraPos - IN.positionWS);
                half ndv = saturate(dot(N, V));
                half fresnel = pow(1.0 - ndv, _FresnelPower);

                // sky reflection from the scene's reflection probe (skybox)
                half3 R = reflect(-V, N);
                half4 enc = SAMPLE_TEXTURECUBE_LOD(unity_SpecCube0, samplerunity_SpecCube0, R, _Roughness * 6.0);
                half3 env = DecodeHDREnvironment(enc, unity_SpecCube0_HDR) * _ReflectionBoost;

                // body colour gets lighter toward the horizon
                float dist = length(_WorldSpaceCameraPos - IN.positionWS);
                half3 body = lerp(_DeepColor.rgb, _ShallowColor.rgb, saturate(dist / 120.0) * 0.6 + ndv * 0.15);

                half3 col = lerp(body, env, saturate(fresnel * 0.6 + 0.04));

                // moon / sun highlight
                Light mainLight = GetMainLight();
                half3 H = normalize(mainLight.direction + V);
                half spec = pow(saturate(dot(N, H)), _SpecPower) * _SpecIntensity;
                col += mainLight.color * spec;

                return half4(col, 1);
            }
            ENDHLSL
        }
    }
    Fallback Off
}
