using UnityEngine;
using Gamekit3D;

// Glowing ball. Its color cycles continuously through hue (base color + emission, picked up by Bloom).
// Touching it plays a particle burst and a sound.
public class MagicBall : MonoBehaviour
{
    public Renderer ballRenderer;
    public ParticleSystem touchParticles;
    public AudioSource touchSound;
    public float hueSpeed = 0.15f;
    public float emissionIntensity = 3f;

    Material m_Mat;
    static readonly int k_BaseColor = Shader.PropertyToID("_BaseColor");
    static readonly int k_EmissionColor = Shader.PropertyToID("_EmissionColor");

    void Awake()
    {
        m_Mat = ballRenderer.material;      // instance, so we don't edit the asset
        m_Mat.EnableKeyword("_EMISSION");
    }

    void Update()
    {
        Color c = Color.HSVToRGB(Mathf.Repeat(Time.time * hueSpeed, 1f), 0.8f, 1f);
        m_Mat.SetColor(k_BaseColor, c);
        m_Mat.SetColor(k_EmissionColor, c * emissionIntensity);
    }

    void OnTriggerEnter(Collider other)
    {
        if (other.GetComponent<PlayerController>() == null) return;
        if (touchParticles != null) touchParticles.Play();
        if (touchSound != null) touchSound.Play();
    }
}
