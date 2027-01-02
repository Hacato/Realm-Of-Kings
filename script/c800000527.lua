--Demolition Integration Scrap Gate
--Rush Duel source 160018053, TCG adaptation
local s,id=GetID()
local DEM=0x801
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.actcost)
 c:RegisterEffect(e)
 local f=Fusion.CreateSummonEff{handler=c,fusfilter=s.fusfilter,matfilter=s.matfilter,extrafil=s.fextra,extraop=s.extraop,desc=aux.Stringid(id,0)}
 f:SetType(EFFECT_TYPE_IGNITION)
 f:SetCode(0)
 f:SetRange(LOCATION_FZONE)
 f:SetCountLimit(1,{id,1})
 f:SetCost(s.fcost)
 c:RegisterEffect(f)
end
s.listed_names={CARD_POLYMERIZATION}
s.listed_series={DEM}
function s.high(c) return c:IsFaceup() and c:IsRace(RACE_WYRM) and c:IsLevelAbove(7) and c:IsAbleToGraveAsCost() end
function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.high,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.poly(c) return c:IsCode(CARD_POLYMERIZATION) and c:IsSpell() and c:IsAbleToGraveAsCost() end
function s.fcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.poly,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.poly,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.fusfilter(c) return c:IsSetCard(DEM) and c:IsType(TYPE_FUSION) end
function s.matfilter(c,e,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and c:IsAbleToGrave() end
function s.gy(c) return c:IsRace(RACE_WYRM) and c:IsMonster() and c:IsAbleToDeck() end
function s.check(tp,sg,fc)
 return not sg:IsExists(function(c) return not c:IsControler(tp) or not c:IsLocation(LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE) or (c:IsLocation(LOCATION_GRAVE) and not s.gy(c)) end,1,nil)
end
function s.fextra(e,tp,mg) return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(s.gy),tp,LOCATION_GRAVE,0,nil),s.check end
function s.extraop(e,fc,tp,sg)
 local gy=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
 if #gy==0 then return true end
 local n=#gy
 Duel.HintSelection(gy,true)
 Duel.SendtoDeck(gy,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 if gy:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=n then return false end
 sg:Sub(gy)
 return true
end
