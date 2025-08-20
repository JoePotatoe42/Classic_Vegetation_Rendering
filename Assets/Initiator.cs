using UnityEngine;

public class Initiator : MonoBehaviour {
    public int resolution = 100;
    public int abundance = 1;
    public Material Material, Material2, Material3;
    public Mesh Mesh;
    public Texture2D Noise;

    private ComputeShader initializareShader;
    private ComputeBuffer PositionBuffer;
    private const string Heightmap = "_Heightmap";

    void Start() {
        //initializarea bufferului si a informatiilor necesare popularii sale
        resolution *= abundance;
        initializareShader = Resources.Load<ComputeShader>("GeneratorCoordonate");
        PositionBuffer = new ComputeBuffer(resolution * resolution, 4 * 4);
        int kernel = initializareShader.FindKernel("InitializeGrass");
        initializareShader.SetInt("_Dimension", resolution);
        initializareShader.SetInt("_Scale", abundance);
        initializareShader.SetTexture(kernel, "_Heightmap", Noise);
        initializareShader.SetBuffer(kernel, "_GrassPositionsBuffer", PositionBuffer);
        initializareShader.Dispatch(kernel, Mathf.CeilToInt(resolution / 8.0f), Mathf.CeilToInt(resolution / 8.0f), 1);
        
        Material.SetBuffer("positionBuffer", PositionBuffer);
        Material.SetTexture(Heightmap, Noise);
        Material2 = new Material(Material);
        Material3 = new Material(Material);

    }

    void Update() {
        //generarea celor 3 planuri cu textura cu iarba, in forma de stea, in fiecare cadru
        Material.SetBuffer("positionBuffer", PositionBuffer);
        Material.SetFloat("_Rotation", 0.0f);
        Graphics.DrawMeshInstancedProcedural(Mesh, 0, Material, new Bounds(Vector3.zero, new Vector3(-500.0f, 200.0f, 500.0f)), PositionBuffer.count);
       
        Material2.SetBuffer("positionBuffer", PositionBuffer);
        Material2.SetFloat("_Rotation", 50.0f);
        Graphics.DrawMeshInstancedProcedural(Mesh, 0, Material2, new Bounds(Vector3.zero, new Vector3(-500.0f, 200.0f, 500.0f)), PositionBuffer.count);
        
        Material3.SetBuffer("positionBuffer", PositionBuffer);
        Material3.SetFloat("_Rotation", -50.0f);
        Graphics.DrawMeshInstancedProcedural(Mesh, 0, Material3, new Bounds(Vector3.zero, new Vector3(-500.0f, 200.0f, 500.0f)), PositionBuffer.count);
       
        
    }
    
    void OnDisable() {
        PositionBuffer.Release();
        PositionBuffer = null;
    }
}
