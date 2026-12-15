import pcbnew
#


#Sensor element Witdth and Height
WS = 10 # mm
HS = 10 # mm
n = 3  # no of fingers, Must be odd number, => 2n + 1


#Grid 
centre = [150, 100]
delx = 15
dely = 15
Nx = 2  # grid : Nx x Ny
Ny = 2

w = HS/(2*n*(1+1/3) + 1) # track width
LD = WS - w
d = w + w/3 #finger separation

def pcbpoint(p):
    return pcbnew.wxPointMM(float(p[0]), float(p[1]))

def placevia(board, vialoc, width=1.5, drill=0.8):
    loc = pcbnew.VECTOR2I_MM(vialoc[0], vialoc[1])
    via = pcbnew.PCB_VIA(board)
    via.SetPosition(loc)
    via.SetDrill(int(drill * 1e6))
    via.SetWidth(int(width * 1e6))
    board.Add(via)   

def maskup(board, loc, d, layer):
        pts = [ 
        pcbnew.VECTOR2I_MM((loc[0]- d), (loc[1] - d)),
        pcbnew.VECTOR2I_MM((loc[0]+ d), (loc[1] - d)),
        pcbnew.VECTOR2I_MM((loc[0]+ d), (loc[1] + d)),
        pcbnew.VECTOR2I_MM((loc[0]- d), (loc[1] + d))
        ]
        sps = pcbnew.SHAPE_POLY_SET()
        chain = pcbnew.SHAPE_LINE_CHAIN()
        for (x,y) in pts:
            chain.Append(x, y)
        chain.SetClosed(True)
        sps.AddOutline(chain)
        ps = pcbnew.PCB_SHAPE(board, pcbnew.SHAPE_T_POLY)
        ps.SetPolyShape(sps)
        ps.SetFilled(True)
        ps.SetLayer(layer)
        board.Add(ps)  

class grid(pcbnew.ActionPlugin):
    """Draw a track and via
    """
    def defaults( self ):
        self.name = "ESF grid"
        self.category = "Sensor"
        self.description = "Draws a esf sensor of type 1"
        self.show_toolbar_button = True

    def Run( self ):
        board = pcbnew.GetBoard()
 #       group = pcbnew.PCB_GROUP(board)
 #       board.Add(group)

        LAYER = pcbnew.F_Cu
        for ii in range(-Nx, Nx+1):
            for jj in range(-Ny, Ny+1):
                    sensor_loc = [150 + ii * delx, 100 + jj * dely]
                    LAYER = pcbnew.In2_Cu
                    via1 = [sensor_loc[0] - LD/2 - (delx - HS)/2, sensor_loc[1] + (-3) * d]
                    via2 = [sensor_loc[0] - LD/2 - (delx - HS)/2, sensor_loc[1] - (-2) * d + d/2]

            # Place S1 Fingers
                    LAYER = pcbnew.F_Cu
                    x1, x2, y1, y2 = 0, 0, 0, 0
                    for i in range(-n, n + 1):

                        x1, y1 = sensor_loc[0] - LD/2, sensor_loc[1] + i * d
                        x2, y2 = sensor_loc[0] + LD/2, sensor_loc[1] + i * d     
                        track = pcbnew.PCB_TRACK(board)
                        track.SetWidth(int(w * 1e6))
                        track.SetLayer(LAYER) 
                        loc = pcbnew.VECTOR2I_MM(x1,y1)
                        track.SetStart(loc)
                        loc = pcbnew.VECTOR2I_MM(x2,y2)
                        track.SetEnd(loc)
                        board.Add(track)
# VIA and track

                    placevia(board, via1)
                    maskup(board, via1, 1.5/2, board.GetLayerID("F.Mask") )
                    maskup(board, via1, 1.5/2, board.GetLayerID("B.Mask") )

                    x2, y2 = sensor_loc[0] - LD/2, sensor_loc[1] + (-3) * d     
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(w * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(via1[0], via1[1])
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track)


                    #connector
                    x1, y1 = sensor_loc[0] - LD/2, sensor_loc[1] - n * d
                    x2, y2 = sensor_loc[0] - LD/2, sensor_loc[1] + n * d
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(0.2 * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(x1,y1)
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track)            

               # Place S2 Fingers
                    LAYER = pcbnew.B_Cu
                    for i in range(-n+1, n+1):
                        x1, y1 = sensor_loc[0] - LD/2, sensor_loc[1] - i * d + d/2    
                        x2, y2 = sensor_loc[0] + LD/2, sensor_loc[1] - i * d + d/2

                        track = pcbnew.PCB_TRACK(board)
                        track.SetWidth(int(w * 1e6))
                        track.SetLayer(LAYER)
                        loc = pcbnew.VECTOR2I_MM(x1,y1)
                        track.SetStart(loc)
                        loc = pcbnew.VECTOR2I_MM(x2,y2)
                        track.SetEnd(loc)
                        board.Add(track)

# VIA and track
                    placevia(board, via2)
                    maskup(board, via2, 1.5/2, board.GetLayerID("F.Mask") )
                    maskup(board, via2, 1.5/2, board.GetLayerID("B.Mask") )

                    x2, y2 = sensor_loc[0] - LD/2, sensor_loc[1] + (2) * d + d/2     
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(w * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(via2[0], via2[1])
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track)                        

            # # Bottom Edge
                    x1, y1 = sensor_loc[0] - HS/2+w/6, sensor_loc[1] + n * d + w/2 - w/6
                    x2, y2 = sensor_loc[0] + HS/2-w/6, sensor_loc[1] + n * d + w/2 - w/6
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(w/3 * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(x1,y1)
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track)
                    
            # # Top Edge
                    x1, y1 = sensor_loc[0] - HS/2+w/6, sensor_loc[1] - n * d - w/2 + w/6
                    x2, y2 = sensor_loc[0] + HS/2-w/6, sensor_loc[1] - n * d - w/2 + w/6
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(w/3 * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(x1,y1)
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track) 


                    #connector
                    x1, y1 = sensor_loc[0] + LD/2, sensor_loc[1] + n * d + w/2 - w/6
                    x2, y2 = sensor_loc[0] + LD/2, sensor_loc[1] - n * d - w/2 + w/6
                    track = pcbnew.PCB_TRACK(board)
                    track.SetWidth(int(0.2 * 1e6))
                    track.SetLayer(LAYER) 
                    loc = pcbnew.VECTOR2I_MM(x1,y1)
                    track.SetStart(loc)
                    loc = pcbnew.VECTOR2I_MM(x2,y2)
                    track.SetEnd(loc)
                    board.Add(track) 

        fs = 10e6

grid().register()