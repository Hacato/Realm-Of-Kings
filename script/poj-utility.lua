--Shared summoning utilities for Pursuer of Justice / Sacred Stones.
POJ=POJ or {}
local p=POJ
p.SET=0x816
p.STONE=0x5510
p.EIRIKA=800000154
p.FRELIA=800000164
function p.mon(c) return c:IsSetCard(p.SET) and c:IsMonster() end
function p.frelia(c) return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_LINK) and c:GetFlagEffect(p.FRELIA)>0 end
function p.ritlevel(c,rc)
 if p.frelia(c) then return 6 end
 local lv=c:GetRitualLevel(rc)
 return math.max(lv&0xffff,lv>>16)
end
function p.ritmat(c,e,tp,rc,banish)
 if not c:IsMonster() or c==rc or c==e:GetHandler() or p.ritlevel(c,rc)<=0 then return false end
 if c:IsLocation(LOCATION_GRAVE) then
  return (banish or p.mon(c)) and c:IsAbleToRemove() and aux.NecroValleyFilter(aux.TRUE)(c)
 end
 if not (p.frelia(c) or c:IsCanBeRitualMaterial(rc,tp)) then return false end
 return banish and c:IsAbleToRemove() or not banish and c:IsReleasableByEffect()
end
function p.ritgroup(e,tp,rc,banish)
 return Duel.GetMatchingGroup(p.ritmat,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,nil,e,tp,rc,banish)
end
function p.ritcheck(e,tp,rc)
 return function(sg)
  local sum=sg:GetSum(p.ritlevel,rc)
  if sum<6 or Duel.GetMZoneCount(tp,sg)<=0 then return false end
  -- Require a minimal group for the 6+ total (unless an extra field material is necessary to open a zone).
  for tc in aux.Next(sg) do
   local rem=sg:Clone();rem:RemoveCard(tc)
   if sum-p.ritlevel(tc,rc)>=6 and Duel.GetMZoneCount(tp,rem)>0 then return false end
  end
  return true
 end
end
function p.ritfilter(c,e,tp,banish)
 if not c:IsCode(p.EIRIKA) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) then return false end
 local g=p.ritgroup(e,tp,c,banish)
 return #g>0 and aux.SelectUnselectGroup(g,e,tp,1,math.min(#g,7),p.ritcheck(e,tp,c),0)
end
function p.canrit(e,tp,banish)
 local loc=LOCATION_HAND|(banish and LOCATION_DECK or 0)
 return Duel.IsExistingMatchingCard(p.ritfilter,tp,loc,0,1,nil,e,tp,banish)
end
function p.ritual(e,tp,banish)
 local loc=LOCATION_HAND|(banish and LOCATION_DECK or 0)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=Duel.SelectMatchingCard(tp,p.ritfilter,tp,loc,0,1,1,nil,e,tp,banish):GetFirst()
 if not rc then return end
 local g=p.ritgroup(e,tp,rc,banish)
 local mat=aux.SelectUnselectGroup(g,e,tp,1,math.min(#g,7),p.ritcheck(e,tp,rc),1,tp,banish and HINTMSG_REMOVE or HINTMSG_RELEASE,p.ritcheck(e,tp,rc))
 if #mat==0 or not p.ritcheck(e,tp,rc)(mat) then return end
 rc:SetMaterial(mat)
 local rg=banish and Group.CreateGroup() or mat:Filter(Card.IsLocation,nil,LOCATION_HAND|LOCATION_MZONE)
 local bg=banish and mat or mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
 if #rg>0 and Duel.Release(rg,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#rg then return end
 if #bg>0 and Duel.Remove(bg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#bg then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
function p.banmat(c,e)
 return c:IsMonster() and c~=e:GetHandler() and c:IsAbleToRemove() and aux.NecroValleyFilter(aux.TRUE)(c)
end
function p.fusgroup(e,tp)
 return Duel.GetMatchingGroup(p.banmat,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,nil,e)
end
function p.fusfilter(c,e,tp,mg)
 return c:IsSetCard(p.SET) and c:IsType(TYPE_FUSION)
 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,nil,tp)
end
function p.canfusion(e,tp)
 return Duel.IsExistingMatchingCard(p.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,p.fusgroup(e,tp))
end
function p.fusion(e,tp)
 local mg=p.fusgroup(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,p.fusfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst()
 if not tc then return end
 local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
 if #mat==0 then return end
 tc:SetMaterial(mat)
 if Duel.Remove(mat,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
function p.synmat(c,e,tp,sc)
 return p.banmat(c,e) and c:IsCanBeSynchroMaterial(sc) and c:GetSynchroLevel(sc)>0
 and (c:IsType(TYPE_TUNER) or p.mon(c))
end
function p.syncgroup(e,tp,sc)
 return Duel.GetMatchingGroup(p.synmat,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,nil,e,tp,sc)
end
function p.syncheck(tp,sc)
 return function(sg)
  return sg:FilterCount(Card.IsType,nil,TYPE_TUNER)==1 and #sg>=2
  and sg:CheckWithSumEqual(Card.GetSynchroLevel,sc:GetLevel(),#sg,#sg,sc)
  and Duel.GetLocationCountFromEx(tp,tp,sg,sc)>0
 end
end
function p.synfilter(c,e,tp)
 if not c:IsSetCard(p.SET) or not c:IsType(TYPE_SYNCHRO) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) then return false end
 local g=p.syncgroup(e,tp,c)
 return #g>=2 and aux.SelectUnselectGroup(g,e,tp,2,math.min(#g,c:GetLevel()),p.syncheck(tp,c),0)
end
function p.cansynchro(e,tp) return Duel.IsExistingMatchingCard(p.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
function p.synchro(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,p.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if not sc then return end
 local g=p.syncgroup(e,tp,sc);local sg=aux.SelectUnselectGroup(g,e,tp,2,math.min(#g,sc:GetLevel()),p.syncheck(tp,sc),1,tp,HINTMSG_REMOVE,p.syncheck(tp,sc))
 if #sg==0 or not p.syncheck(tp,sc)(sg) then return end
 sc:SetMaterial(sg)
 if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_SYNCHRO)~=#sg then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
function p.linkmat(c,e,tp,lc)
 return p.mon(c) and p.banmat(c,e) and c:IsCanBeLinkMaterial(lc,tp)
end
function p.linkgroup(e,tp,lc) return Duel.GetMatchingGroup(p.linkmat,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,nil,e,tp,lc) end
function p.linkvalue(c) return c:IsType(TYPE_LINK) and (1|(c:GetLink()<<16)) or 1 end
function p.linkcheck(tp,lc)
 return function(sg)
  return sg:CheckWithSumEqual(p.linkvalue,lc:GetLink(),#sg,#sg)
    and Duel.GetLocationCountFromEx(tp,tp,sg,lc)>0
 end
end
function p.linkmin(lc) return lc:GetLink()==1 and 1 or 2 end
function p.linkfilter(c,e,tp)
 if not c:IsType(TYPE_LINK) or not c:IsSetCard(p.SET) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_LINK,tp,false,false) then return false end
 local g=p.linkgroup(e,tp,c);local min=p.linkmin(c)
 return #g>=min and aux.SelectUnselectGroup(g,e,tp,min,math.min(#g,c:GetLink()),p.linkcheck(tp,c),0)
end
function p.canlink(e,tp) return Duel.IsExistingMatchingCard(p.linkfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
function p.link(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local lc=Duel.SelectMatchingCard(tp,p.linkfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if not lc then return end
 local g=p.linkgroup(e,tp,lc);local min=p.linkmin(lc)
 local sg=aux.SelectUnselectGroup(g,e,tp,min,math.min(#g,lc:GetLink()),p.linkcheck(tp,lc),1,tp,HINTMSG_REMOVE,p.linkcheck(tp,lc))
 if #sg==0 or not p.linkcheck(tp,lc)(sg) then return end
 lc:SetMaterial(sg)
 if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_LINK)~=#sg then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(lc,SUMMON_TYPE_LINK,tp,tp,false,false,POS_FACEUP)>0 then lc:CompleteProcedure() end
end
