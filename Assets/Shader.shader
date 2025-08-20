Shader "Unlit/Shader" {
    Properties {
    _MainTex ("Textura", 2D) = "white" {}
    _TipColor ("Culoare vârf", Color) = (1, 1, 1, 1)
    _UpperColor ("Culoare superioară", Color) = (0.2, 0.9, 0.2, 1)
    _LowerColor ("Culoare inferioară ", Color) = (0.4, 0.8, 0.4, 1)
    _BottomColor ("Culoare rădăcini", Color) = (0.2, 0.2, 0.2, 1)
    _MinY ("Min Y", Float) = 0.0
    _MaxY ("Max Y", Float) = 2.0
    }

    SubShader {
        Cull Off
        Zwrite On

        Pass {
            CGPROGRAM
            
            #pragma vertex vert
            #pragma fragment frag
            
            #pragma target 4.5

            #include "UnityPBSLighting.cginc"
            #include "AutoLight.cginc"

            //informatii pentru fiecare vertex
            struct VertexData {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            //de vertex la fragment
            struct v2f {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float1 height : TEXCOORD1;
            };

            //declaratie de valori
            float4 _BottomColor;
            float4 _LowerColor;
            float4 _UpperColor;
            float4 _TipColor;
            float _MinY;
            float _MaxY;
            sampler2D _MainTex;
            float4 _MainTex_ST;
            StructuredBuffer<float4> positionBuffer;
            float _Rotation;

            //functie de rotire, poate fi folosita si pentru a simula Billboarding
            float4 Rotate (float4 vertex, float degrees) {
                float angle = degrees * UNITY_PI / 180.0;
                float sinOfAlpha, cosOfAlpha;
                sincos(angle, sinOfAlpha, cosOfAlpha);
                float2x2 rotationMatrix = float2x2(cosOfAlpha, -sinOfAlpha, sinOfAlpha, cosOfAlpha);
                return float4(mul(rotationMatrix, vertex.xz), vertex.yw).xzyw;
            }

            //calcul pozitii varfuri folosind bufferul creat
            v2f vert (VertexData v, uint instanceID : SV_INSTANCEID) {
                v2f o;
            
                float3 localPosition = Rotate(v.vertex, _Rotation).xyz;
                float4 worldPosition = float4(positionBuffer[instanceID].xyz + localPosition, 1.0f);

                //inaltimea texturii este direct proportionala cu valoarea din textura de zgomot(alb ofera inaltimea mai mare)
                worldPosition.y *= positionBuffer[instanceID].w;
                worldPosition.xz += sin(_Time.y + worldPosition.x * 0.5) * 0.05;


                
                o.vertex = UnityObjectToClipPos(worldPosition);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.height=worldPosition.y;
                
                return o;
            }

            //calcul culori textura finala
            fixed4 frag (v2f i) : SV_Target {

                //functionalitatile de baza
                fixed4 col = tex2D(_MainTex, i.uv);
                clip( col.a - 0.8 );
                float3 lightDir = _WorldSpaceLightPos0.xyz;
                float ndotl = DotClamped(lightDir, normalize(float3(0, 1, 0)));
                
                //functionalitatile pentru gradientul de culori
                float y01 = saturate((i.height - _MinY) / (_MaxY - _MinY));
                float bottomToLower = smoothstep(0.0, 0.3, y01);
                float lowerToUpper = smoothstep(0.3, 0.7, y01);
                float upperToTip = smoothstep(0.7, 1.0, y01);

                //interpolarea liniara intre culori
                float4 lowerBlend = lerp(_BottomColor, _LowerColor, bottomToLower);
                float4 upperBlend = lerp(_UpperColor, _TipColor, upperToTip);
                float4 fullBlend = lerp(lowerBlend, upperBlend, lowerToUpper);
                fixed4 finalColor = col * ndotl * fullBlend;
                finalColor.a = (col * ndotl).a;
                    
                return finalColor;
            }

            ENDCG
        }
    }
}
