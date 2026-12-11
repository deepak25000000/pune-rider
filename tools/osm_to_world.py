#!/usr/bin/env python3
"""Convert a locally downloaded OSM XML extract to local-metre world data.
Output is a preparation format, not yet consumed by the arcade grid renderer.
No network calls, API keys or external dependencies.
"""
import argparse
import json
import math
import xml.etree.ElementTree as ET
from pathlib import Path

R = 6_371_000

def convert(path, lat0, lon0):
    nodes = {}
    ways = []
    for _, element in ET.iterparse(path, events=('end',)):
        if element.tag == 'node':
            lat = float(element.attrib['lat']); lon = float(element.attrib['lon'])
            x = R * math.radians(lon-lon0) * math.cos(math.radians(lat0))
            z = -R * math.radians(lat-lat0)
            nodes[element.attrib['id']] = [round(x,2), round(z,2)]
            element.clear()
        elif element.tag == 'way':
            tags = {t.attrib['k']: t.attrib['v'] for t in element.findall('tag')}
            refs = [n.attrib['ref'] for n in element.findall('nd')]
            if 'highway' in tags or 'building' in tags:
                ways.append((element.attrib['id'], refs, tags))
            element.clear()
        elif element.tag == 'relation':
            element.clear()
    roads, buildings = [], []
    for id_, refs, tags in ways:
        if len(refs)<2 or not all(n in nodes for n in refs): continue
        points = [nodes[n] for n in refs]
        if 'highway' in tags and tags['highway'] not in {'footway','steps','path','cycleway','construction','proposed'}:
            roads.append({'id':id_, 'kind':tags['highway'], 'name':tags.get('name',''), 'points':points, 'oneway':tags.get('oneway','no')})
        if 'building' in tags and len(refs)>=4 and refs[0]==refs[-1]:
            try: height = max(2.5, min(100, float(tags.get('height', float(tags.get('building:levels','2'))*3.0))))
            except ValueError: height = 6.0
            buildings.append({'id':id_, 'kind':tags['building'], 'name':tags.get('name',''), 'height_m':height, 'footprint':points})
    return {'schema':1, 'origin':{'lat':lat0,'lon':lon0}, 'units':'metres; +x east, +z south', 'attribution':'© OpenStreetMap contributors — https://www.openstreetmap.org/copyright', 'license':'ODbL-1.0', 'roads':roads,'buildings':buildings}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('input',type=Path); p.add_argument('output',type=Path)
    p.add_argument('--lat',type=float,default=18.5195); p.add_argument('--lon',type=float,default=73.8553)
    a=p.parse_args(); data=convert(a.input,a.lat,a.lon)
    a.output.parent.mkdir(parents=True,exist_ok=True)
    a.output.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print(f"{len(data['roads'])} roads, {len(data['buildings'])} buildings -> {a.output}")

if __name__=='__main__': main()
