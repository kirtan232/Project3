using UnityEngine;
using UnityEngine.Events;
using Gamekit3D;

// Large trigger collider on a child object. Reports whether Ellen is inside it.
[RequireComponent(typeof(Collider))]
public class BoxProximity : MonoBehaviour
{
    public RotatingBox target;

    void OnTriggerEnter(Collider other)
    {
        if (other.GetComponent<PlayerController>() != null) target.SetNear(true);
    }

    void OnTriggerExit(Collider other)
    {
        if (other.GetComponent<PlayerController>() != null) target.SetNear(false);
    }
}
