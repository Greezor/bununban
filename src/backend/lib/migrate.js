import { join } from 'node:path'

import lists from '../stores/lists'
import lua from '../stores/lua'
import blobs from '../stores/blobs'
import settings from '../stores/settings'

import { APPDATA_DIR } from './appdata'

export default async (version, addNewResources) => {

	if( Bun.semver.satisfies(version, '<0.3.0') ){
		// settings
		await settings.set('hostname', '0.0.0.0');
		await settings.set('port', '8008');
		await settings.set('password', '');
		await settings.set('updater.self', true);
		await settings.set('updater.zapret2', true);
		await settings.set('updater.profiles', true);
		await settings.set('updater.lists', true);
		await settings.set('updater.lua', true);
		await settings.set('updater.blobs', true);
		await settings.set('updater.new-resources', true);
		await settings.set('updater.interval', 1000 * 60 * 60 * 24);
		await settings.set('updater.on-startup', true);
		await settings.set('antidpi.debug', false);

		if( process.platform === 'win32' ){
			await settings.set('hostname', 'localhost');
			await settings.set('startup.args', '--wf-tcp-out=80,443-65535 --wf-udp-out=80,443-65535');
		}

		// resources
		if( addNewResources ){
			// delete old files
			await Bun.$`rm -rf ${ join(APPDATA_DIR, 'files') }`;
			for(const store of [ lists, lua, blobs ]){
				for(const key of Object.keys(await store.getAll())){
					await store.delete(key);
				}
			}
			
			// profiles
			await settings.set('profiles', [
				{ name: 'google', active: true, priority: 3, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/google.sh', content: '' },
				{ name: 'quic', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/quic.sh', content: '' },
				{ name: 'discord', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/discord.sh', content: '' },
				{ name: 'stun', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/stun.sh', content: '' },
				{ name: 'wireguard', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/wireguard.sh', content: '' },
				{ name: 'tls', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/tls.sh', content: '' },
				{ name: 'mtproto', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/mtproto.sh', content: '' },
				{ name: 'unknown-udp', active: true, priority: 1, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/unknown-udp.sh', content: '' },
				{ name: 'unknown-tcp', active: true, priority: 1, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/unknown-tcp.sh', content: '' },
			]);

			// ipsets
			await lists.set('ipset-all', { syncUrl: 'https://raw.githubusercontent.com/V3nilla/IPSets-For-Bypass-in-Russia/refs/heads/main/ipset-all.txt' });
			await lists.set('ipset-exclude', { syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/ipset/zapret-hosts-user-exclude.txt.default' });
			await lists.set('ipset-telegram', { syncUrl: 'https://core.telegram.org/resources/cidr.txt' });
			await lists.set('ipset-roblox', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/ipsets/roblox.txt' });

			// lists
			await lists.set('rulist', { syncUrl: 'https://raw.githubusercontent.com/bol-van/rulist/refs/heads/main/reestr_hostname.txt' });
			await lists.set('google', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/google.txt' });
			await lists.set('apple', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-apple.txt' });
			await lists.set('cloudflare', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-cloudflare.txt' });
			await lists.set('discord', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-discord.txt' });
			await lists.set('instagram', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-instagram.txt' });
			await lists.set('meta', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-meta.txt' });
			await lists.set('rezka', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-rezka.txt' });
			await lists.set('rutor', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-rutor.txt' });
			await lists.set('rutracker', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-rutracker.txt' });
			await lists.set('soundcloud', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-soundcloud.txt' });
			await lists.set('speedtest', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-speedtest.txt' });
			await lists.set('telegram', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-telegram.txt' });
			await lists.set('tor', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-tor.txt' });
			await lists.set('twitter', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-twitter.txt' });
			await lists.set('viber', { syncUrl: 'https://raw.githubusercontent.com/ankddev/zapret-discord-youtube/refs/heads/main/lists/list-viber.txt' });
			await lists.set('riotgames', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/riotgames.txt' });
			await lists.set('roblox', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/roblox.txt' });
			await lists.set('vrchat', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/vrchat.txt' });
			await lists.set('whatsapp', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/whatsapp.txt' });
			await lists.set('other', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lists/other.txt' });
			await lists.set('custom', { syncUrl: '' });

			// create empty file for custom list
			await Bun.write( join(APPDATA_DIR, 'files', 'lists', 'custom'), '' );

			// lua
			await lua.set('zapret-lib', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/lua/zapret-lib.lua' });
			await lua.set('zapret-antidpi', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/lua/zapret-antidpi.lua' });
			await lua.set('zapret-auto', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/lua/zapret-auto.lua' });
			await lua.set('bununban-lib', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lua/bununban-lib.lua' });

			// fakes
			await blobs.set('quic_initial_www_google_com', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/files/fake/quic_initial_www_google_com.bin' });
			await blobs.set('tls_clienthello_www_google_com', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/files/fake/tls_clienthello_www_google_com.bin' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.3.2') ){
		if( addNewResources ){
			await lists.set('ipset-heartopia', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/ipsets/heartopia.txt' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.3.4') ){
		if( addNewResources ){
			await lists.delete('ipset-heartopia');
		}
	}

	if( Bun.semver.satisfies(version, '<0.3.6') ){
		if( addNewResources ){
			await lists.set('ipset-telegram', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/ipsets/telegram.txt' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.0') ){
		await settings.set('antidpi.args', (
			await settings.get('startup.args')
		));
		
		await settings.delete('startup.args');

		await settings.set('dns.active', true);
		await settings.set('dns.nameserver', '8.8.8.8');
		await settings.set('dns.doh', true);
		await settings.set('dns.doh-url', 'https://dns.google/dns-query');
		await settings.set('dns.hosts', []);
		await settings.set('dns.hosts-mem', 500);
		await settings.set('dns.hosts-ttl', 0);

		if( process.platform === 'win32' ){
			await settings.set('antidpi.args', '--wf-tcp-out=80,443-65535 --wf-udp-out=80,443-65535 --wf-tcp-in=80,443-65535 --wf-udp-in=80,443-65535');
		}

		if( addNewResources ){
			await lists.set('dns.malw.link.hosts', { syncUrl: 'https://raw.githubusercontent.com/ImMALWARE/dns.malw.link/refs/heads/master/hosts' });
			await settings.set('dns.hosts', ['dns.malw.link.hosts']);

			await lists.set('user-hostlist-exclude', { syncUrl: '' });
			await lists.set('user-ipset-exclude', { syncUrl: '' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.1') ){
		if( addNewResources ){
			// create empty files for user lists
			await Bun.write( join(APPDATA_DIR, 'files', 'lists', 'user-hostlist-exclude'), '' );
			await Bun.write( join(APPDATA_DIR, 'files', 'lists', 'user-ipset-exclude'), '' );
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.3') ){
		await settings.set('dns.active', true);
	}

	if( Bun.semver.satisfies(version, '<0.4.4') ){
		if( process.platform === 'win32' ){
			await settings.set('antidpi.args', '--wf-tcp-out=80,443,1024-65535 --wf-udp-out=443,1024-65535');
		}

		if( addNewResources ){
			await settings.set('dns.doh-url', 'https://xbox-dns.ru/dns-query');

			//hosts
			await lists.set('hosts', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/hosts/hosts' });
			await settings.set('dns.hosts', ['hosts']);

			const listsDir = join(APPDATA_DIR, 'files', 'lists');
			const listsFiles = [
				'ipset-all',
				'ipset-telegram',
				'ipset-roblox',
				
				'rulist',
				'apple',
				'cloudflare',
				'discord',
				'instagram',
				'meta',
				'rezka',
				'rutor',
				'rutracker',
				'soundcloud',
				'speedtest',
				'telegram',
				'tor',
				'twitter',
				'viber',
				'riotgames',
				'roblox',
				'vrchat',
				'whatsapp',
				'other',
				'custom',

				'dns.malw.link.hosts',
			];

			for(const filename of listsFiles){
				await lists.delete(filename);

				try{
					await Bun.file(join(listsDir, filename)).delete();
				}
				catch(e){}
			}
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.5') ){
		if( addNewResources ){
			await settings.set('profiles', (
				( await settings.get('profiles') )
					.filter(({ name }) => (
						!['google', 'mtproto']
							.includes(name)
					))
			));

			await lists.delete('google');
			await lists.delete('hosts');
			
			await lists.set('NoADS_RU_bypass2', { syncUrl: 'https://raw.githubusercontent.com/Zalexanninev15/NoADS_RU/refs/heads/main/hosts/bypass2.txt' });

			await settings.set('dns.doh-url', 'https://dns.google/dns-query');
			await settings.set('dns.hosts', ['NoADS_RU_bypass2']);
			await settings.set('dns.hosts-mem', 10000);
			await settings.set('dns.hosts-ttl', 300);
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.6') ){
		if( addNewResources ){
			await lists.set('hosts', { syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/hosts/hosts' });
			await lists.delete('NoADS_RU_bypass2');

			await settings.set('dns.doh-url', 'https://dns.malw.link/dns-query');
			await settings.set('dns.hosts', ['hosts']);
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.7') ){
		if( addNewResources ){
			await settings.set('dns.active', true);
			await settings.set('dns.doh', true);
			await settings.set('dns.doh-url', 'https://dns.google/dns-query');
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.8') ){
		if( addNewResources ){
			await lists.set('malw-hosts', { syncUrl: 'https://raw.githubusercontent.com/ImMALWARE/dns.malw.link/refs/heads/master/hosts' });
			await settings.set('dns.hosts', ['hosts', 'malw-hosts']);
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.9') ){
		if( addNewResources ){
			await lua.set('quic-mod', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lua/quic-mod.lua' });

			await lists.delete('malw-hosts');
			await lists.set('astracat-hosts', { syncUrl: 'https://raw.githubusercontent.com/ASTRACAT2022/host-DNS/refs/heads/main/base_hosts.txt' });
			await settings.set('dns.hosts', ['hosts', 'astracat-hosts']);
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.12') ){
		if( process.platform === 'win32' ){
			await settings.set('antidpi.args', '--wf-tcp-out=80,443,1024-65535 --wf-udp-out=443,1024-65535 --wf-tcp-in=80,443');
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.13') ){
		if( addNewResources ){
			await settings.set('profiles', [
				...( await settings.get('profiles') ),
				{ name: 'dtls', active: true, priority: 2, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/dtls.sh', content: '' },
			]);

			await lists.delete('astracat-hosts');
			await lists.set('geohide-hosts', { syncUrl: 'https://dns.geohide.ru:8443/hosts' });
			await settings.set('dns.hosts', (
				( await settings.get('dns.hosts') )
					.map(hosts => hosts === 'astracat-hosts' ? 'geohide-hosts' : hosts)
			));
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.14') ){
		if( addNewResources ){
			await lists.set('github-hosts', { syncUrl: 'https://hosts.gitcdn.top/hosts.txt' });
			await settings.set('dns.hosts', (
				( await settings.get('dns.hosts') )
					.map(hosts => hosts === 'hosts' ? ['hosts', 'github-hosts'] : [hosts])
					.flat()
			));
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.15') ){
		if( addNewResources ){
			await lists.set('geohide-hosts', { syncUrl: 'https://raw.githubusercontent.com/Internet-Helper/GeoHideDNS/refs/heads/main/hosts/eu/hosts' });

			await settings.set('dns.nameserver', '1.1.1.1');
			await settings.set('dns.doh-url', 'https://one.one.one.one/dns-query');

			await settings.set('updater.interval', 1000 * 60 * 60 * 3);
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.16') ){
		if( addNewResources ){
			await settings.set('dns.nameserver', '8.8.8.8');
			await settings.set('dns.doh-url', 'https://dns.google/dns-query');
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.17') ){
		if( addNewResources ){
			await lists.delete('geohide-hosts');
			await lists.set('bypass-hosts', { syncUrl: 'https://raw.githubusercontent.com/ImMALWARE/dns.malw.link/refs/heads/master/hosts' });
			await settings.set('dns.hosts', (
				( await settings.get('dns.hosts') )
					.map(hosts => hosts === 'geohide-hosts' ? 'bypass-hosts' : hosts)
			));

			await blobs.delete('tls_clienthello_www_google_com');
			await blobs.delete('quic_initial_www_google_com');
			await blobs.set('tls_google', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/fakes/tls_google.bin' });
			await blobs.set('quic_google', { active: true, syncUrl: 'https://raw.githubusercontent.com/bol-van/zapret2/refs/heads/master/files/fake/quic_initial_www_google_com.bin' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.18') ){
		if( addNewResources ){
			await blobs.delete('tls_google');
			await blobs.set('tls_google_kyber', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/fakes/tls_google_kyber.bin' });

			await lua.delete('quic-mod');
			await lua.set('quic-tools', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/lua/quic-tools.lua' });
		}
	}

	if( Bun.semver.satisfies(version, '<0.4.19') ){
		if( addNewResources ){
			await blobs.delete('quic_google');
			await blobs.set('quic_google_kyber_pkn1', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/fakes/quic_google_kyber_pkn1.bin' });
			await blobs.set('quic_google_kyber_pkn2', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/fakes/quic_google_kyber_pkn2.bin' });
			await blobs.set('quic_google_kyber_pkn3', { active: true, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/fakes/quic_google_kyber_pkn3.bin' });

			await settings.set('profiles', [
				...( await settings.get('profiles') ),
				{ name: 'fake-quic', active: true, priority: 3, syncUrl: 'https://raw.githubusercontent.com/Greezor/bununban/refs/heads/master/resources/profiles/fake-quic.sh', content: '' },
			]);
		}
	}

}