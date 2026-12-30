#!/usr/bin/env python3

import click
import ipaddress
import subprocess


def handle_ip_string(ctx, param, value):
    try:
        return ipaddress.ip_network(value)
    except ValueError:
        raise click.BadParameter(f'{value} is not a valid IP range.')


@click.command()
@click.option("--if_name", default="ogstun", help="TUN interface name.")
@click.option("--ip_range", default='10.45.1.0/24', callback=handle_ip_string,
              help="IP range of the TUN interface.")
def main(if_name, ip_range):
    gateway = str(next(ip_range.hosts()))
    prefix = ip_range.prefixlen

    # Create the TUN interface and assign the UE subnet gateway address.
    subprocess.run(["ip", "tuntap", "add", "dev", if_name, "mode", "tun"], check=True)
    subprocess.run(["ip", "addr", "add", f"{gateway}/{prefix}", "dev", if_name], check=True)
    subprocess.run(["ip", "link", "set", "dev", if_name, "up"], check=True)

    # Allow traffic from the UE subnet to reach other networks (for example the
    # host running the gNB or the Internet) and accept traffic arriving on ogstun.
    subprocess.run([
        "iptables", "-t", "nat", "-A", "POSTROUTING",
        "-s", str(ip_range), "!", "-o", if_name, "-j", "MASQUERADE"
    ], check=False)
    subprocess.run(["iptables", "-A", "INPUT", "-i", if_name, "-j", "ACCEPT"], check=False)


if __name__ == "__main__":
    main()
