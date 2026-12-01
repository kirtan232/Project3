using UnityEngine;
using Gamekit3D;

// LighthouseToggle: the spotlight pivot spins continuously. Ellen touching the tower toggles light + rotation.
public class LighthouseToggle : MonoBehaviour
{
    public Transform lightPivot;       // parent of the Spot Light; rotated around Y
    public Light spotLight;
    public float degreesPerSecond = 90f;

    bool m_On = true;

    void Update()
    {
        if (m_On)
            lightPivot.Rotate(0f, degreesPerSecond * Time.deltaTime, 0f, Space.World);
    }

    // Called by Unity when Ellen enters the tower's (larger) trigger collider.
    void OnTriggerEnter(Collider other)
    {
        if (other.GetComponent<PlayerController>() == null) return;
        m_On = !m_On;
        spotLight.enabled = m_On;       // light off/on; rotation stops/resumes via m_On check in Update()
    }
}
