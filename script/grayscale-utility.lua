--Shared Grayscale mechanics.
Grayscale=Grayscale or {}
local g=Grayscale
g.SET=0x2410
function g.mon(c) return c:IsSetCard(g.SET) and c:IsMonster() end
function g.face(c) return c:IsFaceup() and g.mon(c) end
function g.lightfiend(c) return c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_LIGHT) end
function g.xyz(c) return g.face(c) and c:IsType(TYPE_XYZ) end
function g.link(c) return g.face(c) and c:IsType(TYPE_LINK) end
function g.linklimit(e,c) return c and not c:IsSetCard(g.SET) end
function g.effect(c,i,t,code,range,idcount,cat,prop,con,cost,tg,op)
 local e=Effect.CreateEffect(c)
 if i~=nil then e:SetDescription(aux.Stringid(c:GetOriginalCode(),i)) end
 e:SetType(t)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if idcount then e:SetCountLimit(1,idcount) end
 if cat then e:SetCategory(cat) end
 if prop then e:SetProperty(prop) end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 c:RegisterEffect(e)
 return e
end
function g.selftg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function g.selfop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function g.pure(e,tp)
 local x=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 return #x==0 or x:FilterCount(g.face,nil)==#x
end
function g.discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
 Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST|REASON_DISCARD)
end
function g.detach(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:CheckRemoveOverlayCard(tp,n,REASON_COST) end
 c:RemoveOverlayCard(tp,n,n,REASON_COST)
 end
end
function g.xyzgroup(sg,tp,xc)
 return sg:IsExists(function(c) return c:IsAttribute(ATTRIBUTE_LIGHT,xc,SUMMON_TYPE_XYZ,tp) and c:IsRace(RACE_FIEND,xc,SUMMON_TYPE_XYZ,tp) end,1,nil)
end
function g.attmat(c,e,tp,xc)
 return c~=xc and not c:IsType(TYPE_TOKEN) and not c:IsImmuneToEffect(e) and c:IsCanBeXyzMaterial(xc,tp,REASON_EFFECT)
end
function g.alt_rank(c) return g.xyz(c) and c:IsRank(8) end
function g.alt_link(c) return g.link(c) and c:IsLink(4) end
function g.alt_group(tc,tp)
 return Duel.GetMatchingGroup(function(c) return (g.alt_rank(c) or g.alt_link(c)) and c:IsCanBeXyzMaterial(tc,tp) end,tp,LOCATION_MZONE,0,nil)
end
function g.alt_check(tc,tp)
 return function(sg) return #sg==2 and sg:IsExists(g.alt_rank,1,nil) and sg:IsExists(g.alt_link,1,nil) and Duel.GetLocationCountFromEx(tp,tp,sg,tc)>0 end
end
function g.alt_can(tc,tp)
 local mg=g.alt_group(tc,tp)
 return #mg>=2 and aux.SelectUnselectGroup(mg,nil,tp,2,2,g.alt_check(tc,tp),0)
end
function g.alt_select(tc,tp)
 local mg=g.alt_group(tc,tp)
 return aux.SelectUnselectGroup(mg,nil,tp,2,2,g.alt_check(tc,tp),1,tp,HINTMSG_XMATERIAL,g.alt_check(tc,tp))
end
