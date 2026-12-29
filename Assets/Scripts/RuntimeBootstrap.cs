using UnityEngine;

public static class RuntimeBootstrap
{
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    private static void CreatePrototype()
    {
        if (Object.FindObjectOfType<PrototypeWorld>() != null) return;
        new GameObject("Prototype World").AddComponent<PrototypeWorld>();
    }
}

public class PrototypeWorld : MonoBehaviour
{
    private Material ground, road, sidewalk, window, treeLeaf, trunk;
    private readonly Color[] buildingColors = {
        new Color(0.69f,0.64f,0.55f), new Color(0.48f,0.57f,0.64f),
        new Color(0.72f,0.70f,0.63f), new Color(0.58f,0.52f,0.47f),
        new Color(0.61f,0.66f,0.58f)
    };

    private void Start()
    {
        CreateMaterials();
        CreateLighting();
        CreateCity();
        CreatePlayer();
        CreateHud();
    }

    private Material MakeMaterial(Color color)
    {
        Shader shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null) shader = Shader.Find("Standard");
        Material material = new Material(shader);
        material.color = color;
        return material;
    }

    private void CreateMaterials()
    {
        ground = MakeMaterial(new Color(0.24f,0.40f,0.25f));
        road = MakeMaterial(new Color(0.13f,0.15f,0.17f));
        sidewalk = MakeMaterial(new Color(0.53f,0.53f,0.49f));
        window = MakeMaterial(new Color(0.20f,0.40f,0.52f));
        treeLeaf = MakeMaterial(new Color(0.13f,0.34f,0.16f));
        trunk = MakeMaterial(new Color(0.28f,0.17f,0.10f));
    }

    private void CreateLighting()
    {
        RenderSettings.ambientLight = new Color(0.68f,0.70f,0.74f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(0.66f,0.74f,0.82f);
        RenderSettings.fogDensity = 0.003f;
        GameObject sun = new GameObject("Sun");
        Light light = sun.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.15f;
        sun.transform.rotation = Quaternion.Euler(48f,-32f,0f);
    }

    private GameObject Box(string name, Vector3 position, Vector3 scale, Material material)
    {
        GameObject obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = name;
        obj.transform.position = position;
        obj.transform.localScale = scale;
        obj.GetComponent<Renderer>().sharedMaterial = material;
        return obj;
    }

    private void CreateCity()
    {
        Box("City Ground", new Vector3(0,-0.3f,0), new Vector3(180,0.5f,180), ground);
        for (int i=-4; i<=4; i++)
        {
            float p=i*20f;
            Box("North South Road",new Vector3(p,0.01f,0),new Vector3(9,0.08f,180),road);
            Box("East West Road",new Vector3(0,0.02f,p),new Vector3(180,0.08f,9),road);
            Box("Roadside Walkway",new Vector3(p-5.3f,0.08f,0),new Vector3(1.5f,0.16f,180),sidewalk);
            Box("Roadside Walkway",new Vector3(p+5.3f,0.08f,0),new Vector3(1.5f,0.16f,180),sidewalk);
            Box("Roadside Walkway",new Vector3(0,0.08f,p-5.3f),new Vector3(180,0.16f,1.5f),sidewalk);
            Box("Roadside Walkway",new Vector3(0,0.08f,p+5.3f),new Vector3(180,0.16f,1.5f),sidewalk);
        }
        for (int x=-4; x<=4; x++)
        for (int z=-4; z<=4; z++)
        {
            if (x==0 && z==0) continue;
            float centerX=x*20f+10f, centerZ=z*20f+10f;
            float height=6f+Mathf.Abs((x*17+z*11)%17);
            float width=7f+Mathf.Abs((x+z*3)%3);
            Material facade=MakeMaterial(buildingColors[Mathf.Abs(x*5+z*3)%buildingColors.Length]);
            Box("Building",new Vector3(centerX,height/2f,centerZ),new Vector3(width,height,width),facade);
            for (int floor=1; floor<Mathf.FloorToInt(height/2f); floor++)
                Box("Building Windows",new Vector3(centerX,floor*2f,centerZ-width/2f-0.015f),
                    new Vector3(width*0.68f,0.75f,0.04f),window);
        }
        Box("Central Park Lawn",new Vector3(0,0.03f,13f),new Vector3(15,0.1f,9),ground);
        for (int i=0;i<7;i++)
        {
            float x=-6f+i*2f;
            Box("Park Tree Trunk",new Vector3(x,1.1f,13f),new Vector3(0.35f,2.2f,0.35f),trunk);
            GameObject crown=GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.name="Park Tree Crown";
            crown.transform.position=new Vector3(x,2.6f,13f);
            crown.transform.localScale=Vector3.one*2.1f;
            crown.GetComponent<Renderer>().sharedMaterial=treeLeaf;
        }
        Material lamp=MakeMaterial(new Color(0.12f,0.13f,0.14f));
        Material bulb=MakeMaterial(new Color(1f,0.88f,0.55f));
        for(int i=-3;i<=3;i++)
        {
            float z=i*20f+7f;
            Box("Street Light Pole",new Vector3(7f,3f,z),new Vector3(0.16f,6f,0.16f),lamp);
            Box("Street Light Arm",new Vector3(7.7f,5.8f,z),new Vector3(1.5f,0.14f,0.14f),lamp);
            Box("Street Light",new Vector3(8.3f,5.7f,z),new Vector3(0.55f,0.2f,0.45f),bulb);
        }
    }

    private void CreatePlayer()
    {
        GameObject player=GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name="Player";
        player.transform.position=new Vector3(0,1.1f,-3f);
        player.GetComponent<Renderer>().material=MakeMaterial(new Color(0.12f,0.32f,0.78f));
        Destroy(player.GetComponent<CapsuleCollider>());
        CharacterController controller=player.AddComponent<CharacterController>();
        controller.height=1.9f; controller.radius=0.4f; controller.center=Vector3.zero;
        player.AddComponent<ThirdPersonController>();

        GameObject cameraObject=new GameObject("Main Camera");
        cameraObject.tag="MainCamera";
        Camera camera=cameraObject.AddComponent<Camera>();
        camera.fieldOfView=65f;
        cameraObject.AddComponent<AudioListener>();
        FollowCamera follow=cameraObject.AddComponent<FollowCamera>();
        follow.SetTarget(player.transform);
        cameraObject.transform.position=player.transform.position+new Vector3(0,4,-6);
    }

    private void CreateHud() { new GameObject("Prototype HUD").AddComponent<PrototypeHUD>(); }
}

public class PrototypeHUD : MonoBehaviour
{
    private GUIStyle style;
    private void OnGUI()
    {
        if(style==null)
        {
            style=new GUIStyle(GUI.skin.label);
            style.fontSize=Mathf.Max(14,Screen.height/45);
            style.normal.textColor=Color.white;
        }
        GUI.Box(new Rect(12,12,Mathf.Min(440,Screen.width-24),78),"");
        GUI.Label(new Rect(24,18,420,30),"OPEN WORLD MOBILE  |  PROTOTYPE 01",style);
        GUI.Label(new Rect(24,48,420,30),Application.isMobilePlatform
            ? "Drag left side to move  •  Drag right side to look"
            : "WASD: move  •  SHIFT: run  •  Right mouse: look",style);
    }
}
