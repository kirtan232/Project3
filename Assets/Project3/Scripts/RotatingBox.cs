using UnityEngine;
using Gamekit3D;

// Attach to the deadly box. Needs: an Animator whose controller has a bool "Spinning",
// a small solid collider (blocks Ellen) and a larger trigger collider (this script's detection).
// Proximity child "NearZone" has ProximitySensor -> SetNear(); the touch trigger lives on the box itself.
public class RotatingBox : MonoBehaviour
{
    public Animator animator;
    static readonly int k_Spinning = Animator.StringToHash("Spinning");

    public void SetNear(bool near)
    {
        animator.SetBool(k_Spinning, near);
    }

    // Box's own (slightly larger than the solid) trigger collider: Ellen touched the box.
    void OnTriggerEnter(Collider other)
    {
        PlayerController pc = other.GetComponent<PlayerController>();
        if (pc != null)
            pc.Die(new Damageable.DamageMessage());   // plays EllenDeath, then respawns at the checkpoint
    }
}
