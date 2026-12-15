'use strict';
'require view';

/* ZWRT project page: links to the project site and this firmware's
 * repository. Static content only - no ubus calls, no UCI access.
 */

return view.extend({
	render: function() {
		var links = [
			[ _('Project site'), 'https://zwrt.us.ci',
			  _('ZWRT firmware overview, install guide and downloads') ],
			[ _('Firmware repository'), 'https://github.com/jerome3389-a11y/ipq807x-nss',
			  _('Source, build workflow and documentation for this firmware') ],
			[ _('Firmware releases'), 'https://github.com/jerome3389-a11y/ipq807x-nss/releases',
			  _('Stable and beta downloads for this firmware') ]
		];

		var rows = links.map(function(link) {
			return E('tr', { 'class': 'tr' }, [
				E('td', { 'class': 'td left', 'style': 'width:33%' },
					E('a', {
						'href': link[1],
						'target': '_blank',
						'rel': 'noopener noreferrer'
					}, link[0])),
				E('td', { 'class': 'td left' }, link[2])
			]);
		});


		var updateBox = E('div', { 'class': 'cbi-section' }, [
			E('h3', {}, _('Firmware updates')),
			E('p', {}, _('Checking for updates...'))
		]);
		fetch('https://api.github.com/repos/jerome3389-a11y/ipq807x-nss/releases/latest')
		.then(function(r){ if (!r.ok) throw new Error(r.status); return r.json(); })
		.then(function(rel){
			updateBox.innerHTML = '';
			updateBox.appendChild(E('h3', {}, _('Firmware updates')));
			updateBox.appendChild(E('p', {}, _('Latest stable: ') + rel.tag_name));
			var pre = E('pre', { 'style': 'white-space:pre-wrap' }, rel.body || '');
			updateBox.appendChild(pre);
			updateBox.appendChild(E('p', {}, E('a', {'href': rel.html_url, 'target':'_blank', 'rel':'noopener noreferrer'}, _('View release'))));
		}).catch(function(){
			updateBox.innerHTML = '';
			updateBox.appendChild(E('h3', {}, _('Firmware updates')));
			updateBox.appendChild(E('p', {}, _('Update check failed.')));
		});

		return E('div', { 'class': 'cbi-map' }, [
			E('h2', {}, _('ZWRT')),
			E('div', { 'class': 'cbi-map-descr' },
				_('This router runs ZWRT, an OpenWrt firmware with NSS hardware acceleration.')),
			E('div', { 'class': 'cbi-section' }, [
				E('table', { 'class': 'table' }, rows)
			]),
			updateBox
		]);
	},

	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
