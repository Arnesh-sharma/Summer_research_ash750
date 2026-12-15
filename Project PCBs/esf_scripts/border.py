import pcbnew
#


MountingHole1 = [104.3576, 54.66]
MountingHole2 = [194.3576, 54.66]
MountingHole3 = [194.3576, 144.66]
MountingHole4 = [104.3576, 144.66]

trackWidth = 6; 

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

def pcbpoint(p):
    return pcbnew.wxPointMM(float(p[0]), float(p[1]))

class border(pcbnew.ActionPlugin):
    """Draw a track and via
    """
    def defaults( self ):
        self.name = "ESF Border"
        self.category = "Border"
        self.description = "Draws a esf sensor of type 1"
        self.show_toolbar_button = True

    def Run( self ):
        board = pcbnew.GetBoard()

# Mounting Hole
        loc = pcbnew.VECTOR2I_MM(MountingHole1[0], MountingHole1[1])
        via = pcbnew.PCB_VIA(board)
        via.SetPosition(loc)
        via.SetDrill(int(3.2 * 1e6))
        via.SetWidth(int(6 * 1e6))
        board.Add(via)
        maskup(board, MountingHole1, trackWidth/2, board.GetLayerID("F.Mask") )
        maskup(board, MountingHole1, trackWidth/2, board.GetLayerID("B.Mask") )


        loc = pcbnew.VECTOR2I_MM(MountingHole2[0], MountingHole2[1])
        via = pcbnew.PCB_VIA(board)
        via.SetPosition(loc)
        via.SetDrill(int(3.2 * 1e6))
        via.SetWidth(int(6 * 1e6))
        board.Add(via)
        maskup(board, MountingHole2, trackWidth/2, board.GetLayerID("F.Mask") )
        maskup(board, MountingHole2, trackWidth/2, board.GetLayerID("B.Mask") )                    

        loc = pcbnew.VECTOR2I_MM(MountingHole3[0], MountingHole3[1])
        via = pcbnew.PCB_VIA(board)
        via.SetPosition(loc)
        via.SetDrill(int(3.2 * 1e6))
        via.SetWidth(int(6 * 1e6))
        board.Add(via)
        maskup(board, MountingHole3, trackWidth/2, board.GetLayerID("F.Mask") )
        maskup(board, MountingHole3, trackWidth/2, board.GetLayerID("B.Mask") )        

        loc = pcbnew.VECTOR2I_MM(MountingHole4[0], MountingHole4[1])
        via = pcbnew.PCB_VIA(board)
        via.SetPosition(loc)
        via.SetDrill(int(3.2 * 1e6))
        via.SetWidth(int(6 * 1e6))
        board.Add(via)
        maskup(board, MountingHole4, trackWidth/2, board.GetLayerID("F.Mask") )
        maskup(board, MountingHole4, trackWidth/2, board.GetLayerID("B.Mask") )        
        pcbnew.Refresh()
# Border Track - top edge
        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.B_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole1[0], MountingHole1[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole2[0], MountingHole2[1])
        track.SetEnd(loc)
        board.Add(track)


        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.F_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole1[0], MountingHole1[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole2[0], MountingHole2[1])
        track.SetEnd(loc)
        board.Add(track)


# Border Track - RHS edge
        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.B_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole2[0], MountingHole2[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole3[0], MountingHole3[1])
        track.SetEnd(loc)
        board.Add(track)

        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.F_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole2[0], MountingHole2[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole3[0], MountingHole3[1])
        track.SetEnd(loc)
        board.Add(track)

# Border Track - Bottom edge
        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.B_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole3[0], MountingHole3[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole4[0], MountingHole4[1])
        track.SetEnd(loc)
        board.Add(track)

        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.F_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole3[0], MountingHole3[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole4[0], MountingHole4[1])
        track.SetEnd(loc)
        board.Add(track)

# Border Track - LHS edge
        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.B_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole1[0], MountingHole1[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole4[0], MountingHole4[1])
        track.SetEnd(loc)
        board.Add(track)

        track = pcbnew.PCB_TRACK(board)
        track.SetLayer(pcbnew.F_Cu)
        track.SetWidth(int(trackWidth * 1e6))       
        loc = pcbnew.VECTOR2I_MM(MountingHole1[0], MountingHole1[1])
        track.SetStart(loc)
        loc = pcbnew.VECTOR2I_MM(MountingHole4[0], MountingHole4[1])
        track.SetEnd(loc)
        board.Add(track)



        fs = 10e6


border().register()