import sys, tempfile, unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from osm_to_world import convert

class MapTests(unittest.TestCase):
    def test_conversion(self):
        xml='''<osm version="0.6"><node id="1" lat="18.5195" lon="73.8553"/><node id="2" lat="18.5195" lon="73.8554"/><node id="3" lat="18.5194" lon="73.8554"/><way id="5"><nd ref="1"/><nd ref="2"/><tag k="highway" v="residential"/></way><way id="6"><nd ref="1"/><nd ref="2"/><nd ref="3"/><nd ref="1"/><tag k="building" v="yes"/><tag k="building:levels" v="3"/></way><way id="7"><nd ref="1"/><nd ref="99"/><tag k="highway" v="primary"/></way></osm>'''
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'synthetic.osm'; p.write_text(xml)
            result=convert(p,18.5195,73.8553)
        self.assertEqual(len(result['roads']),1)
        self.assertEqual(len(result['buildings']),1)
        self.assertEqual(result['roads'][0]['points'][0],[0.,0.])
        self.assertGreater(result['roads'][0]['points'][1][0],10)
        self.assertGreater(result['buildings'][0]['footprint'][2][1],10)
        self.assertEqual(result['buildings'][0]['height_m'],9)
        self.assertEqual(result['license'],'ODbL-1.0')

if __name__=='__main__': unittest.main()
